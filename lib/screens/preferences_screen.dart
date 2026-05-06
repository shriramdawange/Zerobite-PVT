import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

/// User Preferences Screen
/// Allows users to customize their app experience
class PreferencesScreen extends StatelessWidget {
  const PreferencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundGrey,
      appBar: AppBar(
        title: const Text('Preferences'),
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
                // Notifications Section
                _buildSectionTitle(context, 'Notifications'),
                _buildPreferencesCard(
                  context,
                  children: [
                    _buildSwitchTile(
                      context,
                      icon: Icons.notifications_outlined,
                      title: 'Push Notifications',
                      subtitle:
                          'Receive notifications about new donations and requests',
                      value: user.notificationsEnabled,
                      onChanged: (value) async {
                        await authProvider.updatePreferences(
                          notificationsEnabled: value,
                        );
                      },
                    ),
                    _buildDivider(),
                    _buildSwitchTile(
                      context,
                      icon: Icons.email_outlined,
                      title: 'Email Notifications',
                      subtitle: 'Receive weekly updates and newsletters',
                      value: user.notificationsEnabled,
                      onChanged: (value) async {
                        // TODO: Add email notification preference
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingL),

                // Language Section
                _buildSectionTitle(context, 'Language'),
                _buildPreferencesCard(
                  context,
                  children: [
                    _buildLanguageTile(
                      context,
                      currentLanguage: user.language,
                      onChanged: (value) async {
                        await authProvider.updatePreferences(language: value);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingL),

                // Appearance Section
                _buildSectionTitle(context, 'Appearance'),
                _buildPreferencesCard(
                  context,
                  children: [
                    _buildSwitchTile(
                      context,
                      icon: Icons.dark_mode_outlined,
                      title: 'Dark Mode',
                      subtitle: 'Use dark theme throughout the app',
                      value: user.darkModeEnabled,
                      onChanged: (value) async {
                        await authProvider.updatePreferences(
                          darkModeEnabled: value,
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingL),

                // Privacy Section
                _buildSectionTitle(context, 'Privacy & Data'),
                _buildPreferencesCard(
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
                      icon: Icons.download_outlined,
                      title: 'Export Data',
                      subtitle: 'Download your data',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Data export feature coming soon'),
                          ),
                        );
                      },
                    ),
                    _buildDivider(),
                    _buildMenuTile(
                      context,
                      icon: Icons.delete_outline,
                      title: 'Delete Account',
                      subtitle: 'Permanently delete your account and data',
                      textColor: AppTheme.errorRed,
                      onTap: () {
                        _showDeleteAccountDialog(context);
                      },
                    ),
                  ],
                ),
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

  Widget _buildPreferencesCard(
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
    Color? textColor,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(AppTheme.spacingS),
        decoration: BoxDecoration(
          color: (textColor ?? AppTheme.primaryGreen).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
        ),
        child: Icon(icon, color: textColor ?? AppTheme.primaryGreen),
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: Icon(
        Icons.chevron_right,
        color: textColor ?? AppTheme.textGrey,
      ),
      onTap: onTap,
    );
  }

  Widget _buildLanguageTile(
    BuildContext context, {
    required String currentLanguage,
    required ValueChanged<String> onChanged,
  }) {
    final languages = [
      {'code': 'en', 'name': 'English', 'flag': '🇺🇸'},
      {'code': 'es', 'name': 'Español', 'flag': '🇪🇸'},
      {'code': 'fr', 'name': 'Français', 'flag': '🇫🇷'},
      {'code': 'de', 'name': 'Deutsch', 'flag': '🇩🇪'},
      {'code': 'hi', 'name': 'हिन्दी', 'flag': '🇮🇳'},
    ];

    return Column(
      children: languages.map((lang) {
        final isSelected = currentLanguage == lang['code'];
        return ListTile(
          leading: Text(lang['flag']!, style: const TextStyle(fontSize: 24)),
          title: Text(
            lang['name']!,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          trailing: isSelected
              ? const Icon(Icons.check_circle, color: AppTheme.primaryGreen)
              : null,
          onTap: () => onChanged(lang['code']!),
        );
      }).toList(),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      indent: AppTheme.spacingM + 40,
      color: AppTheme.textLight.withValues(alpha: 0.5),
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

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: AppTheme.errorRed),
            SizedBox(width: AppTheme.spacingS),
            Text('Delete Account'),
          ],
        ),
        content: const Text(
          'Are you sure you want to delete your account? This action cannot be undone and all your data will be permanently removed.',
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
                  content: Text('Account deletion feature coming soon'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed),
            child: const Text('Delete Account'),
          ),
        ],
      ),
    );
  }
}
