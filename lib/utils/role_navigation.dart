import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../screens/home_dashboard_screen.dart';
import '../screens/rescuer_screen.dart';
import '../screens/volunteer_registration_screen.dart';
import '../screens/city_map_full_screen.dart';
import '../features/navigation/main_navigation_screen.dart';

/// Role-based navigation helper.
///
/// Maps a user's role string to the correct initial screen.
class RoleNavigation {
  RoleNavigation._(); // prevent instantiation

  static Future<void> navigateBasedOnRole(
    BuildContext context,
    String? role,
    String userId,
  ) async {
    if (!context.mounted) return;

    switch (role?.toLowerCase()) {
      case 'donor':
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const MainNavigationScreen(homeTab: HomeDashboardScreen())),
          (route) => false,
        );
        break;

      case 'volunteer':
        final hasProfile = await _checkVolunteerProfile(userId);
        if (!context.mounted) return;

        if (hasProfile) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const MainNavigationScreen(homeTab: RescuerScreen())),
            (route) => false,
          );
        } else {
          // Keep registration out of bottom nav
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
                builder: (_) => const VolunteerRegistrationScreen()),
            (route) => false,
          );
        }
        break;

      case 'ngo':
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const MainNavigationScreen(homeTab: CityMapFullScreen())),
          (route) => false,
        );
        break;

      // 'recipient' and any unknown role → HomeDashboardScreen
      case 'recipient':
      default:
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const MainNavigationScreen(homeTab: HomeDashboardScreen())),
          (route) => false,
        );
        break;
    }
  }

  /// Returns true if a volunteer profile row exists for [userId].
  static Future<bool> _checkVolunteerProfile(String userId) async {
    try {
      final response = await Supabase.instance.client
          .from('volunteers')
          .select('id')
          .eq('user_id', userId)
          .maybeSingle();

      return response != null;
    } catch (e) {
      debugPrint('RoleNavigation: error checking volunteer profile — $e');
      return false;
    }
  }
}
