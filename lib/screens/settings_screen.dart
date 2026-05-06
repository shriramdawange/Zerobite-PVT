import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import 'sign_in_screen.dart';

/// User Settings Screen
/// Additional settings and account management options
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundGrey,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppTheme.backgroundWhite,
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          final user = authProvider.currentUser;

          if (user == null) {
            return const Center(child: Text('Not logged in'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spacingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Account Section
                _buildSectionTitle(context, 'Account'),
                _buildSettingsCard(
                  context,
                  children: [
                    _buildMenuTile(
                      context,
                      icon: Icons.person_outline,
                      title: 'Account Type',
                      subtitle: _getRoleDisplayName(user.role),
                      onTap: () => _showRoleChangeDialog(context, user.role),
                    ),
                    _buildDivider(),
                    _buildMenuTile(
                      context,
                      icon: Icons.email_outlined,
                      title: 'Email',
                      subtitle: user.email,
                      onTap: () {},
                    ),
                    _buildDivider(),
                    _buildMenuTile(
                      context,
                      icon: Icons.phone_outlined,
                      title: 'Phone',
                      subtitle: user.phoneNumber ?? 'Not set',
                      onTap: () {},
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingL),

                // Security Section
                _buildSectionTitle(context, 'Security'),
                _buildSettingsCard(
                  context,
                  children: [
                    _buildMenuTile(
                      context,
                      icon: Icons.lock_outline,
                      title: 'Change Password',
                      subtitle: 'Update your password',
                      onTap: () => _showChangePasswordDialog(context),
                    ),
                    _buildDivider(),
                    _buildMenuTile(
                      context,
                      icon: Icons.security,
                      title: 'Two-Factor Authentication',
                      subtitle: 'Add an extra layer of security',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('2FA feature coming soon'),
                          ),
                        );
                      },
                    ),
                    _buildDivider(),
                    _buildMenuTile(
                      context,
                      icon: Icons.devices,
                      title: 'Active Sessions',
                      subtitle: 'Manage your logged in devices',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Active sessions feature coming soon',
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingL),

                // Notifications Section
                _buildSectionTitle(context, 'Notifications'),
                _buildSettingsCard(
                  context,
                  children: [
                    _buildSwitchTile(
                      context,
                      icon: Icons.notifications_outlined,
                      title: 'Push Notifications',
                      subtitle: 'Receive push notifications',
                      value: user.notificationsEnabled,
                      onChanged: (value) async {
                        await authProvider.updatePreferences(
                          notificationsEnabled: value,
                        );
                      },
                    ),
                    _buildDivider(),
                    _buildMenuTile(
                      context,
                      icon: Icons.notification_important_outlined,
                      title: 'Notification Settings',
                      subtitle: 'Customize notification preferences',
                      onTap: () {
                        // Navigate to notification settings
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingL),

                // Appearance Section
                _buildSectionTitle(context, 'Appearance'),
                _buildSettingsCard(
                  context,
                  children: [
                    _buildSwitchTile(
                      context,
                      icon: Icons.dark_mode_outlined,
                      title: 'Dark Mode',
                      subtitle: 'Use dark theme',
                      value: user.darkModeEnabled,
                      onChanged: (value) async {
                        await authProvider.updatePreferences(
                          darkModeEnabled: value,
                        );
                      },
                    ),
                    _buildDivider(),
                    _buildMenuTile(
                      context,
                      icon: Icons.language,
                      title: 'Language',
                      subtitle: _getLanguageDisplayName(user.language),
                      onTap: () {
                        _showLanguageDialog(context, user.language);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingL),

                // Support Section
                _buildSectionTitle(context, 'Support'),
                _buildSettingsCard(
                  context,
                  children: [
                    _buildMenuTile(
                      context,
                      icon: Icons.help_outline,
                      title: 'Help Center',
                      subtitle: 'Get help and support',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Help center feature coming soon'),
                          ),
                        );
                      },
                    ),
                    _buildDivider(),
                    _buildMenuTile(
                      context,
                      icon: Icons.feedback_outlined,
                      title: 'Send Feedback',
                      subtitle: 'Help us improve the app',
                      onTap: () => _showFeedbackDialog(context),
                    ),
                    _buildDivider(),
                    _buildMenuTile(
                      context,
                      icon: Icons.star_outline,
                      title: 'Rate the App',
                      subtitle: 'Rate us on the app store',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Thank you for your support!'),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingL),

                // Legal Section
                _buildSectionTitle(context, 'Legal'),
                _buildSettingsCard(
                  context,
                  children: [
                    _buildMenuTile(
                      context,
                      icon: Icons.privacy_tip_outlined,
                      title: 'Privacy Policy',
                      subtitle: 'Read our privacy policy',
                      onTap: () {
                        _showPrivacyPolicy(context);
                      },
                    ),
                    _buildDivider(),
                    _buildMenuTile(
                      context,
                      icon: Icons.description_outlined,
                      title: 'Terms of Service',
                      subtitle: 'Read our terms of service',
                      onTap: () {
                        _showTermsOfService(context);
                      },
                    ),
                    _buildDivider(),
                    _buildMenuTile(
                      context,
                      icon: Icons.info_outline,
                      title: 'About',
                      subtitle: 'App version and info',
                      onTap: () => _showAboutDialog(context),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingL),

                // Sign Out Button
                _buildSignOutButton(context, authProvider),
                const SizedBox(height: AppTheme.spacingXL),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppTheme.spacingXS,
        bottom: AppTheme.spacingS,
      ),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: AppTheme.textCharcoal,
        ),
      ),
    );
  }

  Widget _buildSettingsCard(
    BuildContext context, {
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSwitchTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingS),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
            ),
            child: Icon(icon, color: AppTheme.primaryGreen),
          ),
          const SizedBox(width: AppTheme.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppTheme.spacingXS),
                Text(
                  subtitle,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppTheme.textGrey),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppTheme.primaryGreen,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(AppTheme.spacingS),
        decoration: BoxDecoration(
          color: AppTheme.primaryGreen.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
        ),
        child: Icon(icon, color: AppTheme.primaryGreen),
      ),
      title: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: const Icon(Icons.chevron_right, color: AppTheme.textGrey),
      onTap: onTap,
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      indent: AppTheme.spacingM + 40,
      color: AppTheme.textLight.withValues(alpha: 0.5),
    );
  }

  Widget _buildSignOutButton(BuildContext context, AuthProvider authProvider) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Sign Out'),
              content: const Text('Are you sure you want to sign out?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.errorRed,
                  ),
                  child: const Text('Sign Out'),
                ),
              ],
            ),
          );

          if (confirm == true && context.mounted) {
            await authProvider.signOut();
            if (context.mounted) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const SignInScreen()),
                (route) => false,
              );
            }
          }
        },
        icon: const Icon(Icons.logout, color: AppTheme.errorRed),
        label: const Text(
          'Sign Out',
          style: TextStyle(color: AppTheme.errorRed),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppTheme.errorRed),
          minimumSize: const Size(double.infinity, 56),
        ),
      ),
    );
  }

  String _getRoleDisplayName(String role) {
    switch (role) {
      case 'donor':
        return 'Food Donor';
      case 'volunteer':
        return 'Volunteer';
      case 'recipient':
        return 'Food Recipient';
      case 'admin':
        return 'Admin';
      default:
        return 'User';
    }
  }

  String _getLanguageDisplayName(String code) {
    switch (code) {
      case 'en':
        return 'English';
      case 'es':
        return 'Español';
      case 'fr':
        return 'Français';
      case 'de':
        return 'Deutsch';
      case 'hi':
        return 'हिन्दी';
      default:
        return 'English';
    }
  }

  void _showRoleChangeDialog(BuildContext context, String currentRole) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Account Type'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildRoleOption(
              context,
              role: 'donor',
              label: 'Food Donor',
              description: 'Donate excess food',
              icon: Icons.storefront,
              isSelected: currentRole == 'donor',
            ),
            const SizedBox(height: AppTheme.spacingS),
            _buildRoleOption(
              context,
              role: 'recipient',
              label: 'Food Recipient',
              description: 'Receive donated food',
              icon: Icons.handshake,
              isSelected: currentRole == 'recipient',
            ),
            const SizedBox(height: AppTheme.spacingS),
            _buildRoleOption(
              context,
              role: 'volunteer',
              label: 'Volunteer',
              description: 'Help deliver food',
              icon: Icons.volunteer_activism,
              isSelected: currentRole == 'volunteer',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleOption(
    BuildContext context, {
    required String role,
    required String label,
    required String description,
    required IconData icon,
    required bool isSelected,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? AppTheme.primaryGreen : AppTheme.textGrey,
      ),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? AppTheme.primaryGreen : null,
        ),
      ),
      subtitle: Text(description),
      trailing: isSelected
          ? const Icon(Icons.check_circle, color: AppTheme.primaryGreen)
          : null,
      onTap: isSelected
          ? null
          : () async {
              final authProvider = context.read<AuthProvider>();
              await authProvider.updateRole(role);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Role changed to $label'),
                    backgroundColor: AppTheme.successGreen,
                  ),
                );
              }
            },
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentPasswordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Current Password'),
            ),
            const SizedBox(height: AppTheme.spacingM),
            TextField(
              controller: newPasswordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'New Password'),
            ),
            const SizedBox(height: AppTheme.spacingM),
            TextField(
              controller: confirmPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirm New Password',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (newPasswordController.text !=
                  confirmPasswordController.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Passwords do not match'),
                    backgroundColor: AppTheme.errorRed,
                  ),
                );
                return;
              }
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Password change feature coming soon'),
                ),
              );
            },
            child: const Text('Change Password'),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, String currentLanguage) {
    final languages = [
      {'code': 'en', 'name': 'English'},
      {'code': 'es', 'name': 'Español'},
      {'code': 'fr', 'name': 'Français'},
      {'code': 'de', 'name': 'Deutsch'},
      {'code': 'hi', 'name': 'हिन्दी'},
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: languages.map((lang) {
            final isSelected = currentLanguage == lang['code'];
            return ListTile(
              title: Text(
                lang['name']!,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? AppTheme.primaryGreen : null,
                ),
              ),
              trailing: isSelected
                  ? const Icon(Icons.check, color: AppTheme.primaryGreen)
                  : null,
              onTap: () async {
                final authProvider = context.read<AuthProvider>();
                await authProvider.updatePreferences(language: lang['code']);
                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showFeedbackDialog(BuildContext context) {
    final feedbackController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Feedback'),
        content: TextField(
          controller: feedbackController,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'Tell us what you think...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Thank you for your feedback!'),
                  backgroundColor: AppTheme.successGreen,
                ),
              );
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(AppTheme.spacingL),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTheme.borderRadiusLarge),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.textLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacingM),
            Text(
              'Privacy Policy',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppTheme.spacingM),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  '''Last updated: March 2026

At ZeroBite, we take your privacy seriously. This Privacy Policy explains how we collect, use, disclosure, and safeguard your information when you use our mobile application.

Information We Collect:
- Personal information (name, email, phone number)
- Location data for delivery purposes
- Device information and usage data

How We Use Your Information:
- To provide and maintain our services
- To notify you about changes to our services
- To provide customer support
- To gather analysis or valuable information to improve our services

Data Security:
We implement appropriate technical and organizational security measures to protect your personal information.''',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacingL),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  void _showTermsOfService(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(AppTheme.spacingL),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTheme.borderRadiusLarge),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.textLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacingM),
            Text(
              'Terms of Service',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppTheme.spacingM),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  '''Last updated: March 2026

Welcome to ZeroBite. By using our mobile application, you agree to these terms.

Acceptable Use:
You agree not to use the app for any unlawful purpose or in any way that could damage, disable, overburden, or impair the app.

User Responsibilities:
- Provide accurate and complete information
- Maintain the security of your account
- Not share your account credentials with others

Food Safety:
- All food donors must ensure food is safe for consumption
- Recipients should follow food safety guidelines
- Report any concerns about food quality

Limitation of Liability:
ZeroBite is not responsible for any disputes between users. We provide a platform for connecting donors and recipients.''',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacingL),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.restaurant_menu,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: AppTheme.spacingM),
            const Text('ZeroBite'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version 1.0.0'),
            SizedBox(height: AppTheme.spacingS),
            Text(
              'ZeroBite is a food rescue ecosystem that connects donors with recipients to reduce food waste and help those in need.',
              style: TextStyle(color: AppTheme.textGrey),
            ),
            SizedBox(height: AppTheme.spacingM),
            Text(
              '© 2026 ZeroBite. All rights reserved.',
              style: TextStyle(color: AppTheme.textGrey, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
