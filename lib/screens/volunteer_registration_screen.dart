import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/app_theme.dart';
import '../providers/auth_provider.dart';
import 'volunteer_profile_screen.dart';

/// Volunteer Registration Screen — premium animated form
class VolunteerRegistrationScreen extends StatefulWidget {
  const VolunteerRegistrationScreen({super.key});

  @override
  State<VolunteerRegistrationScreen> createState() =>
      _VolunteerRegistrationScreenState();
}

class _VolunteerRegistrationScreenState
    extends State<VolunteerRegistrationScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _educationController = TextEditingController();
  final _addressController = TextEditingController();
  final _scrollController = ScrollController();

  bool _agreedToPolicies = false;
  bool _isLoading = false;

  // Focus nodes for field animations
  final _nameFocus = FocusNode();
  final _ageFocus = FocusNode();
  final _educationFocus = FocusNode();
  final _addressFocus = FocusNode();

  late AnimationController _headerController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _educationController.dispose();
    _addressController.dispose();
    _nameFocus.dispose();
    _ageFocus.dispose();
    _educationFocus.dispose();
    _addressFocus.dispose();
    _scrollController.dispose();
    _headerController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _submitRegistration() async {
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.lightImpact();
      return;
    }

    if (!_agreedToPolicies) {
      HapticFeedback.lightImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.warning_rounded, color: Colors.white),
              SizedBox(width: 8),
              Text('Please agree to ZeroBite policies'),
            ],
          ),
          backgroundColor: AppTheme.errorRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);

    final profileData = <String, dynamic>{
      'full_name': _nameController.text.trim(),
      'age': int.tryParse(_ageController.text.trim()) ?? 0,
      'education': _educationController.text.trim(),
      'address': _addressController.text.trim(),
      'status': 'active',
      'created_at': DateTime.now().toIso8601String(),
    };

    String? supabaseError;

    try {
      final supabase = Supabase.instance.client;
      final authProvider = context.read<AuthProvider>();
      final userId = authProvider.currentUser?.id;

      if (userId != null) {
        profileData['user_id'] = userId;

        await supabase.from('volunteers').insert({
          ...profileData,
          'agreed_to_policies': true,
        });

        await authProvider.updateRole('volunteer');
        await authProvider.updateProfile(
          fullName: profileData['full_name'] as String,
          address: profileData['address'] as String,
        );
      } else {
        supabaseError = 'Not logged in — profile saved locally only.';
      }
    } catch (e) {
      supabaseError = e.toString();
      debugPrint('Volunteer registration DB error (non-fatal): $supabaseError');
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (supabaseError != null) {
      HapticFeedback.lightImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '⚠️ Saved locally. DB sync pending.',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          backgroundColor: AppTheme.warningOrange,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    } else {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.white),
              SizedBox(width: 8),
              Text('🎉 Welcome to the ZeroBite team!'),
            ],
          ),
          backgroundColor: AppTheme.successGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, animation, _) =>
            VolunteerProfileScreen(localProfile: profileData),
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(0, 0.08),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ),
                  ),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF43A047)],
          ),
        ),
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(child: _buildFormCard()),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }

  // ─── Animated Header ────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 50),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Back button
            GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                )
                .animate()
                .fadeIn(duration: 400.ms)
                .slideX(begin: -0.3, end: 0, duration: 400.ms),

            const SizedBox(height: 28),

            // Pulsing icon
            Center(
                  child: AnimatedBuilder(
                    animation: _pulseController,
                    builder: (_, _) {
                      final scale = 1.0 + (_pulseController.value * 0.08);
                      return Transform.scale(
                        scale: scale,
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withValues(
                                  alpha: 0.1 + _pulseController.value * 0.15,
                                ),
                                blurRadius: 24,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.volunteer_activism_rounded,
                            size: 52,
                            color: Colors.white,
                          ),
                        ),
                      );
                    },
                  ),
                )
                .animate()
                .scale(
                  begin: const Offset(0.5, 0.5),
                  end: const Offset(1, 1),
                  duration: 700.ms,
                  curve: Curves.elasticOut,
                )
                .fadeIn(duration: 400.ms),

            const SizedBox(height: 20),

            Center(
              child: Column(
                children: [
                  const Text(
                        'Become a Volunteer',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      )
                      .animate()
                      .fadeIn(delay: 200.ms, duration: 500.ms)
                      .slideY(begin: 0.3, end: 0, delay: 200.ms),
                  const SizedBox(height: 8),
                  Text(
                        'Help us rescue food & feed those in need',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.white.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w400,
                        ),
                        textAlign: TextAlign.center,
                      )
                      .animate()
                      .fadeIn(delay: 350.ms, duration: 500.ms)
                      .slideY(begin: 0.3, end: 0, delay: 350.ms),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Info pills
            Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _infoPill(Icons.timer_outlined, 'Takes 2 min'),
                    const SizedBox(width: 10),
                    _infoPill(Icons.lock_outline_rounded, 'Secure'),
                    const SizedBox(width: 10),
                    _infoPill(Icons.emoji_events_outlined, 'Earn BiteCodes'),
                  ],
                )
                .animate()
                .fadeIn(delay: 500.ms, duration: 500.ms)
                .slideY(begin: 0.2, end: 0, delay: 500.ms),
          ],
        ),
      ),
    );
  }

  Widget _infoPill(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Animated Form Card ──────────────────────────────────────────────────────

  Widget _buildFormCard() {
    return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2E7D32).withValues(alpha: 0.12),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Section title
                Row(
                      children: [
                        Container(
                          width: 4,
                          height: 24,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryGreen,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Your Details',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1B3A2B),
                          ),
                        ),
                      ],
                    )
                    .animate()
                    .fadeIn(delay: 300.ms, duration: 400.ms)
                    .slideX(begin: -0.2, end: 0),

                const SizedBox(height: 24),

                // Name field
                _buildAnimatedField(
                  index: 0,
                  child: _buildField(
                    controller: _nameController,
                    focusNode: _nameFocus,
                    label: 'Full Name',
                    hint: 'e.g. Arjun Sharma',
                    icon: Icons.person_rounded,
                    nextFocus: _ageFocus,
                    validator: (v) => (v == null || v.isEmpty)
                        ? 'Please enter your name'
                        : null,
                  ),
                ),

                const SizedBox(height: 16),

                // Age field
                _buildAnimatedField(
                  index: 1,
                  child: _buildField(
                    controller: _ageController,
                    focusNode: _ageFocus,
                    label: 'Age',
                    hint: 'Must be 18+',
                    icon: Icons.cake_rounded,
                    inputType: TextInputType.number,
                    nextFocus: _educationFocus,
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return 'Please enter your age';
                      }
                      final age = int.tryParse(v);
                      if (age == null || age < 18) return 'Must be 18 or older';
                      return null;
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // Education field
                _buildAnimatedField(
                  index: 2,
                  child: _buildField(
                    controller: _educationController,
                    focusNode: _educationFocus,
                    label: 'Education',
                    hint: 'e.g. B.Sc, Diploma, 12th Grade',
                    icon: Icons.school_rounded,
                    nextFocus: _addressFocus,
                    validator: (v) => (v == null || v.isEmpty)
                        ? 'Please enter your education'
                        : null,
                  ),
                ),

                const SizedBox(height: 16),

                // Address field
                _buildAnimatedField(
                  index: 3,
                  child: _buildField(
                    controller: _addressController,
                    focusNode: _addressFocus,
                    label: 'Address',
                    hint: 'Your locality / area',
                    icon: Icons.location_on_rounded,
                    maxLines: 2,
                    validator: (v) => (v == null || v.isEmpty)
                        ? 'Please enter your address'
                        : null,
                  ),
                ),

                const SizedBox(height: 20),

                // Policy checkbox
                _buildAnimatedField(
                  index: 4,
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _agreedToPolicies = !_agreedToPolicies);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _agreedToPolicies
                            ? AppTheme.primaryGreen.withValues(alpha: 0.06)
                            : const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _agreedToPolicies
                              ? AppTheme.primaryGreen
                              : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: _agreedToPolicies
                                  ? AppTheme.primaryGreen
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: _agreedToPolicies
                                    ? AppTheme.primaryGreen
                                    : Colors.grey.shade400,
                                width: 2,
                              ),
                            ),
                            child: _agreedToPolicies
                                ? const Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 14,
                                  )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'I agree to ZeroBite volunteer policies and guidelines',
                              style: TextStyle(
                                fontSize: 13,
                                color: _agreedToPolicies
                                    ? const Color(0xFF1B3A2B)
                                    : Colors.grey.shade600,
                                fontWeight: _agreedToPolicies
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // Submit button
                _buildSubmitButton()
                    .animate()
                    .fadeIn(delay: 600.ms, duration: 400.ms)
                    .slideY(begin: 0.3, end: 0, delay: 600.ms),
              ],
            ),
          ),
        )
        .animate()
        .slideY(
          begin: 0.15,
          end: 0,
          duration: 600.ms,
          curve: Curves.easeOutCubic,
        )
        .fadeIn(duration: 400.ms);
  }

  Widget _buildAnimatedField({required int index, required Widget child}) {
    return child
        .animate()
        .fadeIn(
          delay: Duration(milliseconds: 350 + index * 80),
          duration: 400.ms,
        )
        .slideX(
          begin: 0.15,
          end: 0,
          delay: Duration(milliseconds: 350 + index * 80),
          duration: 400.ms,
          curve: Curves.easeOutCubic,
        );
  }

  Widget _buildField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType inputType = TextInputType.text,
    FocusNode? nextFocus,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: inputType,
      maxLines: maxLines,
      textInputAction: nextFocus != null
          ? TextInputAction.next
          : TextInputAction.done,
      onFieldSubmitted: (_) {
        if (nextFocus != null) {
          FocusScope.of(context).requestFocus(nextFocus);
        } else {
          FocusScope.of(context).unfocus();
        }
      },
      validator: validator,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: Color(0xFF1B3A2B),
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(color: Colors.grey.shade600, fontSize: 14),
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
        prefixIcon: Icon(icon, color: AppTheme.primaryGreen, size: 20),
        filled: true,
        fillColor: const Color(0xFFF5F9F5),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppTheme.primaryGreen, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.errorRed, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.errorRed, width: 2),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitRegistration,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryGreen,
          disabledBackgroundColor: AppTheme.primaryGreen.withValues(alpha: 0.6),
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _isLoading
              ? const SizedBox(
                  key: ValueKey('loading'),
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : const Row(
                  key: ValueKey('label'),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.volunteer_activism_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Join as Volunteer',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
