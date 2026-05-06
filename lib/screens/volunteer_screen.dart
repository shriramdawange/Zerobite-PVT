import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/auth_provider.dart';
import 'volunteer_registration_screen.dart';
import 'volunteer_profile_screen.dart';

/// Volunteer Screen
/// Acts as a routing component for the volunteer flow:
/// - If user has no volunteer profile → show VolunteerRegistrationScreen
/// - If user has a volunteer profile → show VolunteerProfileScreen
/// - While loading → show an empty scaffold with a loading indicator
class VolunteerScreen extends StatefulWidget {
  const VolunteerScreen({super.key});

  @override
  State<VolunteerScreen> createState() => _VolunteerScreenState();
}

class _VolunteerScreenState extends State<VolunteerScreen> {
  bool _isLoading = true;
  bool _hasProfile = false;

  @override
  void initState() {
    super.initState();
    _checkVolunteerProfile();
  }

  Future<void> _checkVolunteerProfile() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final supabase = Supabase.instance.client;
      final authProvider = context.read<AuthProvider>();
      final userId = authProvider.currentUser?.id;

      if (userId != null) {
        // Optimistic check: if user role is already volunteer, they have a profile
        if (authProvider.currentUser?.role == 'volunteer') {
          if (mounted) {
            setState(() {
              _hasProfile = true;
              _isLoading = false;
            });
          }
          return;
        }

        final data = await supabase
            .from('volunteers')
            .select('id')
            .eq('user_id', userId)
            .maybeSingle();

        if (mounted) {
          setState(() {
            _hasProfile = data != null;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _hasProfile = false;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasProfile = false;
          _isLoading = false;
        });
        debugPrint('Error checking volunteer profile: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF0F4F0),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF2E7D32),
          ),
        ),
      );
    }

    if (!_hasProfile) {
      return const VolunteerRegistrationScreen();
    }

    return const VolunteerProfileScreen();
  }
}
