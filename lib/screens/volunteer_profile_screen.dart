import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/app_theme.dart';
import '../providers/auth_provider.dart';

/// Complete Volunteer Profile Screen
/// Shows profile, BiteCodes, campaigns, completed operations.
///
/// [localProfile] can be passed directly from the registration form
/// as a fallback when Supabase is unavailable or the row hasn't synced yet.
class VolunteerProfileScreen extends StatefulWidget {
  final Map<String, dynamic>? localProfile;

  const VolunteerProfileScreen({super.key, this.localProfile});

  @override
  State<VolunteerProfileScreen> createState() => _VolunteerProfileScreenState();
}

class _VolunteerProfileScreenState extends State<VolunteerProfileScreen> {
  Map<String, dynamic>? _volunteerData;
  bool _isLoading = true;
  int _biteCodes = 0;
  int _completedOperations = 0;
  int _totalMealsDelivered = 0;
  String _volunteerLevel = 'Bronze';

  @override
  void initState() {
    super.initState();
    _loadVolunteerProfile();
  }

  Future<void> _loadVolunteerProfile() async {
    setState(() => _isLoading = true);

    // If data was passed directly from the registration form, use it immediately.
    // This makes the profile work even when Supabase is unavailable.
    if (widget.localProfile != null) {
      setState(() {
        _volunteerData = widget.localProfile;
        _completedOperations = 0;
        _totalMealsDelivered = 0;
        _biteCodes = 0;
        _volunteerLevel = 'Bronze';
        _isLoading = false;
      });
      // Also try to sync from DB in the background (fire & forget)
      _syncFromDatabase();
      return;
    }

    await _syncFromDatabase();
  }

  Future<void> _syncFromDatabase() async {
    try {
      final supabase = Supabase.instance.client;
      final authProvider = context.read<AuthProvider>();
      final userId = authProvider.currentUser?.id;

      if (userId == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      final data = await supabase
          .from('volunteers')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      if (!mounted) return;

      if (data != null) {
        final completedDonations = await supabase
            .from('donations')
            .select()
            .eq('volunteer_id', userId)
            .eq('status', 'delivered')
            .count();

        final completedCount = completedDonations.count;

        final mealsData = await supabase
            .from('donations')
            .select('quantity')
            .eq('volunteer_id', userId)
            .eq('status', 'delivered');

        int totalMeals = 0;
        for (var donation in mealsData) {
          totalMeals += (donation['quantity'] as int?) ?? 0;
        }

        if (mounted) {
          setState(() {
            _volunteerData = data;
            _completedOperations = completedCount;
            _totalMealsDelivered = totalMeals;
            _biteCodes = _completedOperations * 50;
            _volunteerLevel = _calculateLevel(_biteCodes);
            _isLoading = false;
          });
        }
      } else if (_volunteerData == null) {
        // Only set loading false if we have no local data either
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint('VolunteerProfileScreen: DB sync error — $e');
      if (mounted && _volunteerData == null) {
        setState(() => _isLoading = false);
      } else if (mounted) {
        // Already showing local data — silently ignore DB error
        setState(() => _isLoading = false);
      }
    }
  }

  String _calculateLevel(int points) {
    if (points >= 1000) return 'Platinum';
    if (points >= 500) return 'Gold';
    if (points >= 200) return 'Silver';
    return 'Bronze';
  }

  Color _getLevelColor(String level) {
    switch (level) {
      case 'Platinum':
        return const Color(0xFFE5E4E2);
      case 'Gold':
        return const Color(0xFFFFD700);
      case 'Silver':
        return const Color(0xFFC0C0C0);
      default:
        return const Color(0xFFCD7F32);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return _buildShimmerLoading();

    // ── "No profile" safety fallback ─────────────────────────────────────────
    // This should never normally appear after the registration flow fix,
    // but acts as a guard in case Supabase returns null unexpectedly.
    if (_volunteerData == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person_off, size: 64, color: AppTheme.textGrey),
              const SizedBox(height: 16),
              const Text(
                'Profile not found.\nPlease complete volunteer registration.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textGrey),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                ),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundGrey,
      body: CustomScrollView(
        slivers: [
          // App Bar with Profile Header
          _buildSliverAppBar(),

          // BiteCodes Section
          SliverToBoxAdapter(child: _buildBiteCodesSection()),

          // Stats Cards
          SliverToBoxAdapter(child: _buildStatsCards()),

          // Upcoming Campaigns
          SliverToBoxAdapter(child: _buildUpcomingCampaigns()),

          // Completed Operations
          SliverToBoxAdapter(child: _buildCompletedOperations()),

          // Community Volunteers
          SliverToBoxAdapter(child: _buildCommunityVolunteers()),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: AppTheme.primaryGreen,
      automaticallyImplyLeading: false,
      // ── Back button (leading) ─────────────────────────────────────────────
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 18,
          ),
        ),
        tooltip: 'Back',
        onPressed: () {
          Navigator.of(context).pop();
        },
      ),
      // ── Sign out action ───────────────────────────────────────────────────
      actions: [
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.logout_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          tooltip: 'Sign Out',
          onPressed: () async {
            final auth = context.read<AuthProvider>();
            await auth.signOut();
          },
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppTheme.primaryGreen, AppTheme.primaryGreenDark],
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),

                // Avatar with Level Badge
                Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _getLevelColor(_volunteerLevel),
                          width: 4,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.white,
                        child: Text(
                          _getInitials(_volunteerData!['full_name']),
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                      ),
                    ),

                    // Level Badge
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getLevelColor(_volunteerLevel),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Text(
                          _volunteerLevel,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),

                const SizedBox(height: 16),

                // Name
                Text(
                  _volunteerData!['full_name'] ?? 'Volunteer',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 8),

                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified, color: Colors.white, size: 16),
                      SizedBox(width: 6),
                      Text(
                        'Active Volunteer',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Quick Info
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildQuickInfo(
                      Icons.location_on,
                      _volunteerData!['address'] ?? 'Location',
                    ),
                    const SizedBox(width: 20),
                    _buildQuickInfo(
                      Icons.school,
                      _volunteerData!['education'] ?? 'Education',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Shimmer Loading ───────────────────────────────────────────────────────

  Widget _buildShimmerLoading() {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F0),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header shimmer
            Container(height: 300, color: const Color(0xFF2E7D32)),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: List.generate(
                  4,
                  (i) =>
                      Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                          )
                          .animate(onPlay: (c) => c.repeat())
                          .shimmer(
                            duration: 1200.ms,
                            delay: Duration(milliseconds: i * 150),
                            color: Colors.grey.shade100,
                          ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 16),
        const SizedBox(width: 4),
        Text(
          text.length > 18 ? '${text.substring(0, 18)}…' : text,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  String _getInitials(String? name) {
    if (name == null || name.isEmpty) return 'V';
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }

  Widget _buildBiteCodesSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.warningOrange,
            AppTheme.warningOrange.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.warningOrange.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your BiteCodes',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      TweenAnimationBuilder<int>(
                        tween: IntTween(begin: 0, end: _biteCodes),
                        duration: const Duration(milliseconds: 1200),
                        curve: Curves.easeOutCubic,
                        builder: (_, val, _) => Text(
                          val.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 52,
                            fontWeight: FontWeight.w900,
                            height: 1,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text(
                          'points',
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.2),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: Colors.white,
                      size: 38,
                    ),
                  )
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .scale(
                    begin: const Offset(1, 1),
                    end: const Offset(1.12, 1.12),
                    duration: 1200.ms,
                    curve: Curves.easeInOut,
                  ),
            ],
          ),

          const SizedBox(height: 20),

          // Progress to next level
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Progress to ${_getNextLevel(_volunteerLevel)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  Text(
                    '${_getProgressPercentage()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: _getProgressPercentage() / 100),
                  duration: const Duration(milliseconds: 1400),
                  curve: Curves.easeOutCubic,
                  builder: (_, val, _) => LinearProgressIndicator(
                    value: val,
                    backgroundColor: Colors.white.withValues(alpha: 0.25),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.white,
                    ),
                    minHeight: 10,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0);
  }

  String _getNextLevel(String current) {
    switch (current) {
      case 'Bronze':
        return 'Silver';
      case 'Silver':
        return 'Gold';
      case 'Gold':
        return 'Platinum';
      default:
        return 'Max Level';
    }
  }

  int _getProgressPercentage() {
    int nextLevelPoints = 0;
    int currentLevelPoints = 0;

    switch (_volunteerLevel) {
      case 'Bronze':
        currentLevelPoints = 0;
        nextLevelPoints = 200;
        break;
      case 'Silver':
        currentLevelPoints = 200;
        nextLevelPoints = 500;
        break;
      case 'Gold':
        currentLevelPoints = 500;
        nextLevelPoints = 1000;
        break;
      default:
        return 100;
    }

    return ((_biteCodes - currentLevelPoints) /
            (nextLevelPoints - currentLevelPoints) *
            100)
        .toInt();
  }

  Widget _buildStatsCards() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              'Deliveries',
              _completedOperations.toString(),
              Icons.local_shipping_rounded,
              const Color(0xFF1565C0),
              0,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Meals Saved',
              _totalMealsDelivered.toString(),
              Icons.restaurant_rounded,
              AppTheme.primaryGreen,
              1,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'BiteCodes',
              _biteCodes.toString(),
              Icons.auto_awesome_rounded,
              AppTheme.warningOrange,
              2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
    int index,
  ) {
    return Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.18),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withValues(alpha: 0.15),
                      color.withValues(alpha: 0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 10),
              TweenAnimationBuilder<int>(
                tween: IntTween(begin: 0, end: int.tryParse(value) ?? 0),
                duration: Duration(milliseconds: 1000 + index * 200),
                curve: Curves.easeOutCubic,
                builder: (_, val, _) => Text(
                  val.toString(),
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textGrey,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(
          delay: Duration(milliseconds: 200 + index * 100),
          duration: 400.ms,
        )
        .scale(
          begin: const Offset(0.85, 0.85),
          end: const Offset(1, 1),
          delay: Duration(milliseconds: 200 + index * 100),
          duration: 400.ms,
          curve: Curves.easeOutBack,
        );
  }

  Widget _buildUpcomingCampaigns() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 16),
          child: Text(
            'Upcoming Campaigns',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textCharcoal,
            ),
          ),
        ),

        _buildCampaignCard(
          'Community Food Drive',
          'Saturday, March 15 • 9:00 AM',
          'Help distribute food to 200+ families',
          Icons.groups,
          AppTheme.primaryGreen,
          '50 BiteCodes',
        ),

        _buildCampaignCard(
          'School Meal Program',
          'Monday, March 18 • 12:00 PM',
          'Deliver lunch to local schools',
          Icons.school,
          AppTheme.warningOrange,
          '30 BiteCodes',
        ),
      ],
    );
  }

  Widget _buildCampaignCard(
    String title,
    String datetime,
    String description,
    IconData icon,
    Color color,
    String reward,
  ) {
    return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color, size: 32),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 14,
                          color: AppTheme.textGrey,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            datetime,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textGrey,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textGrey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.warningOrange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.stars,
                            size: 14,
                            color: AppTheme.warningOrange,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            reward,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.warningOrange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(
          delay: Duration(
            milliseconds:
                300 + (_dummyVolunteers.indexOf({'name': title}) + 1) * 80,
          ),
          duration: 400.ms,
        )
        .slideX(begin: 0.15, end: 0, curve: Curves.easeOutCubic);
  }

  Widget _buildCompletedOperations() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 16),
          child: Text(
            'Completed Operations',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textCharcoal,
            ),
          ),
        ),

        _buildOperationCard(
          'Food Rescue Mission',
          'March 8, 2026',
          '45 meals delivered',
          Icons.check_circle,
          AppTheme.successGreen,
          '+50 BiteCodes',
        ),

        _buildOperationCard(
          'Emergency Relief',
          'March 5, 2026',
          '30 meals delivered',
          Icons.check_circle,
          AppTheme.successGreen,
          '+50 BiteCodes',
        ),

        _buildOperationCard(
          'Community Outreach',
          'March 1, 2026',
          '60 meals delivered',
          Icons.check_circle,
          AppTheme.successGreen,
          '+50 BiteCodes',
        ),
      ],
    );
  }

  Widget _buildOperationCard(
    String title,
    String date,
    String details,
    IconData icon,
    Color color,
    String reward,
  ) {
    return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.backgroundGrey, width: 1),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      date,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textGrey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      details,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textGrey,
                      ),
                    ),
                  ],
                ),
              ),

              Text(
                reward,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.warningOrange,
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(delay: 350.ms, duration: 400.ms)
        .slideX(begin: -0.15, end: 0, curve: Curves.easeOutCubic);
  }

  // ─── Community Volunteers Section ─────────────────────────────────────────

  static const List<Map<String, String>> _dummyVolunteers = [
    {
      'name': 'Priya Sharma',
      'address': 'Koramangala, Bangalore',
      'education': 'B.Tech, RVCE',
      'level': 'Gold',
      'deliveries': '24',
      'initials': 'PS',
    },
    {
      'name': 'Rahul Gupta',
      'address': 'Bandra West, Mumbai',
      'education': 'MBA, IIM-A',
      'level': 'Silver',
      'deliveries': '12',
      'initials': 'RG',
    },
    {
      'name': 'Ananya Nair',
      'address': 'Adyar, Chennai',
      'education': 'B.Sc Nutrition, MCC',
      'level': 'Bronze',
      'deliveries': '5',
      'initials': 'AN',
    },
    {
      'name': 'Devraj Patel',
      'address': 'Vastrapur, Ahmedabad',
      'education': 'B.Com, GU',
      'level': 'Platinum',
      'deliveries': '68',
      'initials': 'DP',
    },
  ];

  Widget _buildCommunityVolunteers() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Community Volunteers',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textCharcoal,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${_dummyVolunteers.length + 1} active',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // My card (self) - highlighted
          _buildCommunityCard(
            name: _volunteerData!['full_name'] ?? 'You',
            address: _volunteerData!['address'] ?? 'Your location',
            education: _volunteerData!['education'] ?? '',
            level: _volunteerLevel,
            deliveries: _completedOperations.toString(),
            initials: _getInitials(_volunteerData!['full_name']),
            isSelf: true,
          ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.1, end: 0),

          const SizedBox(height: 10),

          // Dummy community volunteers
          ...List.generate(_dummyVolunteers.length, (i) {
            final v = _dummyVolunteers[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child:
                  _buildCommunityCard(
                        name: v['name']!,
                        address: v['address']!,
                        education: v['education']!,
                        level: v['level']!,
                        deliveries: v['deliveries']!,
                        initials: v['initials']!,
                        isSelf: false,
                      )
                      .animate()
                      .fadeIn(
                        delay: Duration(milliseconds: 80 * (i + 1)),
                        duration: 400.ms,
                      )
                      .slideX(begin: 0.1, end: 0),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCommunityCard({
    required String name,
    required String address,
    required String education,
    required String level,
    required String deliveries,
    required String initials,
    required bool isSelf,
  }) {
    final Color levelColor;
    switch (level) {
      case 'Platinum':
        levelColor = const Color(0xFF7B68EE);
      case 'Gold':
        levelColor = const Color(0xFFFFB300);
      case 'Silver':
        levelColor = const Color(0xFF90A4AE);
      default:
        levelColor = const Color(0xFFCD7F32);
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isSelf
            ? AppTheme.primaryGreen.withValues(alpha: 0.07)
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelf
              ? AppTheme.primaryGreen.withValues(alpha: 0.4)
              : const Color(0xFFEEF2EE),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar with level ring
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: levelColor, width: 3),
            ),
            child: CircleAvatar(
              radius: 26,
              backgroundColor: isSelf
                  ? AppTheme.primaryGreen.withValues(alpha: 0.15)
                  : levelColor.withValues(alpha: 0.12),
              child: Text(
                initials,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isSelf ? AppTheme.primaryGreen : levelColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      isSelf ? '$name (You)' : name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isSelf
                            ? AppTheme.primaryGreen
                            : AppTheme.textCharcoal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 12,
                      color: AppTheme.textGrey,
                    ),
                    const SizedBox(width: 2),
                    Flexible(
                      child: Text(
                        address,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textGrey,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (education.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(
                        Icons.school,
                        size: 12,
                        color: AppTheme.textGrey,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        education,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textGrey,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Right side: level badge + deliveries
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: levelColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  level,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: levelColor,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.local_shipping,
                    size: 13,
                    color: AppTheme.textGrey,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '$deliveries trips',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textGrey,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
