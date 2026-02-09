import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.spacingL),
        children: [
          _buildSettingsGroup('Account', [
            _buildSettingsTile(
                Icons.lock_outline, 'Privacy', 'Manage your privacy settings'),
            _buildSettingsTile(
                Icons.security_outlined, 'Security', 'Change password, 2FA'),
            _buildSettingsTile(
                Icons.language_outlined, 'Language', 'English (US)'),
          ]),
          const SizedBox(height: AppTheme.spacingXL),
          _buildSettingsGroup('Preferences', [
            Consumer<AppState>(
              builder: (context, appState, child) => ListTile(
                leading: const Icon(Icons.dark_mode_outlined,
                    color: AppTheme.textSecondary),
                title: const Text('Dark Mode', style: AppTheme.bodyLarge),
                subtitle: Text(appState.isDarkMode ? 'On' : 'Off',
                    style: AppTheme.bodySmall),
                trailing: Switch(
                  value: appState.isDarkMode,
                  onChanged: (value) => appState.toggleTheme(),
                  activeColor: AppTheme.primaryColor,
                ),
              ),
            ),
            _buildSettingsTile(Icons.notifications_active_outlined,
                'Push Notifications', 'On'),
            _buildSettingsTile(
                Icons.data_usage_outlined, 'Data Usage', 'Optimize for mobile'),
          ]),
          const SizedBox(height: AppTheme.spacingXL),
          _buildSettingsGroup('More', [
            _buildSettingsTile(Icons.info_outline, 'Terms of Service', null),
            _buildSettingsTile(Icons.policy_outlined, 'Privacy Policy', null),
          ]),
        ],
      ),
    );
  }

  Widget _buildSettingsGroup(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 8),
          child: Text(
            title,
            style: AppTheme.bodySmall.copyWith(
                fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
          ),
        ),
        Card(
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsTile(IconData icon, String title, String? subtitle) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.textSecondary),
      title: Text(title, style: AppTheme.bodyLarge),
      subtitle:
          subtitle != null ? Text(subtitle, style: AppTheme.bodySmall) : null,
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: () {},
    );
  }
}
