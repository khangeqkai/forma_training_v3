import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/theme/spacing.dart';
import '../controllers/profile_controller.dart';
import '../widgets/profile_menu_item_widget.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    LoggerService.logUserAction(
      action: 'page_accessed',
      feature: 'profile',
      context: {
        'page_type': 'settings',
        'user_intent': 'view_settings',
        'access_method': 'profile_menu',
      },
    );

    final profileState = ref.watch(profileControllerProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          'Settings',
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary, // White text for auth theme
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(
          color: Theme.of(context).colorScheme.primary, // White back button
        ),
      ),
      body: SingleChildScrollView(
        padding: AppEdgeInsets.md,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(
              context: context,
              title: 'Units & Display',
              children: [
                ProfileMenuItemWidget(
                  icon: Icons.straighten,
                  title: 'Unit System',
                  subtitle: profileState.isMetricUnits 
                    ? 'Metric (kg, cm)' 
                    : 'Imperial (lbs, ft)',
                  onTap: () => _handleToggleUnits(ref),
                  showTrailingIcon: false,
                  trailing: Switch(
                    value: profileState.isMetricUnits,
                    onChanged: (_) => _handleToggleUnits(ref),
                  ),
                ),
              ],
            ),
            
            AppSizedBox.heightLg,
            
            _buildSection(
              context: context,
              title: 'App Preferences',
              children: [
                ProfileMenuItemWidget(
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  subtitle: 'Manage notification preferences',
                  onTap: () => _handleNotifications(context),
                ),
                _buildDivider(context),
                ProfileMenuItemWidget(
                  icon: Icons.dark_mode_outlined,
                  title: 'Theme',
                  subtitle: 'Choose your preferred theme',
                  onTap: () => _handleTheme(context),
                ),
                _buildDivider(context),
                ProfileMenuItemWidget(
                  icon: Icons.language_outlined,
                  title: 'Language',
                  subtitle: 'Select your language',
                  onTap: () => _handleLanguage(context),
                ),
              ],
            ),
            
            AppSizedBox.heightLg,
            
            _buildSection(
              context: context,
              title: 'Data & Privacy',
              children: [
                ProfileMenuItemWidget(
                  icon: Icons.download_outlined,
                  title: 'Export Data',
                  subtitle: 'Download your training data',
                  onTap: () => _handleExportData(context),
                ),
                _buildDivider(context),
                ProfileMenuItemWidget(
                  icon: Icons.delete_outline,
                  title: 'Clear Cache',
                  subtitle: 'Free up storage space',
                  onTap: () => _handleClearCache(context),
                ),
                _buildDivider(context),
                ProfileMenuItemWidget(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                  subtitle: 'View our privacy policy',
                  onTap: () => _handlePrivacyPolicy(context),
                ),
              ],
            ),
            
            AppSizedBox.heightLg,
            
            _buildSection(
              context: context,
              title: 'About',
              children: [
                ProfileMenuItemWidget(
                  icon: Icons.info_outline,
                  title: 'App Version',
                  subtitle: '1.0.0 (Beta)',
                  onTap: () => _handleAppInfo(context),
                  showTrailingIcon: false,
                ),
                _buildDivider(context),
                ProfileMenuItemWidget(
                  icon: Icons.bug_report_outlined,
                  title: 'Report a Bug',
                  subtitle: 'Help us improve the app',
                  onTap: () => _handleReportBug(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required BuildContext context,
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: AppEdgeInsets.horizontalSm,
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        AppSizedBox.heightSm,
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Padding(
      padding: AppEdgeInsets.horizontalMd,
      child: Divider(
        height: 1,
        color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
      ),
    );
  }

  void _handleToggleUnits(WidgetRef ref) {
    LoggerService.logUserAction(
      action: 'unit_system_toggled',
      feature: 'profile',
      context: {
        'current_unit': ref.read(profileControllerProvider).isMetricUnits ? 'metric' : 'imperial',
        'access_method': 'settings_page',
      },
    );

    ref.read(profileControllerProvider.notifier).toggleUnits();
  }

  void _handleNotifications(BuildContext context) {
    LoggerService.logUserAction(
      action: 'settings_item_tapped',
      feature: 'profile',
      context: {
        'setting_item': 'notifications',
        'access_method': 'settings_page',
      },
    );

    _showComingSoonSnackBar(context, 'Notification settings');
  }

  void _handleTheme(BuildContext context) {
    LoggerService.logUserAction(
      action: 'settings_item_tapped',
      feature: 'profile',
      context: {
        'setting_item': 'theme',
        'access_method': 'settings_page',
      },
    );

    _showComingSoonSnackBar(context, 'Theme selection');
  }

  void _handleLanguage(BuildContext context) {
    LoggerService.logUserAction(
      action: 'settings_item_tapped',
      feature: 'profile',
      context: {
        'setting_item': 'language',
        'access_method': 'settings_page',
      },
    );

    _showComingSoonSnackBar(context, 'Language selection');
  }

  void _handleExportData(BuildContext context) {
    LoggerService.logUserAction(
      action: 'settings_item_tapped',
      feature: 'profile',
      context: {
        'setting_item': 'export_data',
        'access_method': 'settings_page',
      },
    );

    _showComingSoonSnackBar(context, 'Data export');
  }

  void _handleClearCache(BuildContext context) {
    LoggerService.logUserAction(
      action: 'settings_item_tapped',
      feature: 'profile',
      context: {
        'setting_item': 'clear_cache',
        'access_method': 'settings_page',
      },
    );

    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Clear Cache'),
          content: const Text(
            'This will clear temporary files and may improve app performance. Continue?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _showComingSoonSnackBar(context, 'Cache clearing');
              },
              child: const Text('Clear'),
            ),
          ],
        );
      },
    );
  }

  void _handlePrivacyPolicy(BuildContext context) {
    LoggerService.logUserAction(
      action: 'settings_item_tapped',
      feature: 'profile',
      context: {
        'setting_item': 'privacy_policy',
        'access_method': 'settings_page',
      },
    );

    _showComingSoonSnackBar(context, 'Privacy policy');
  }

  void _handleAppInfo(BuildContext context) {
    LoggerService.logUserAction(
      action: 'settings_item_tapped',
      feature: 'profile',
      context: {
        'setting_item': 'app_info',
        'access_method': 'settings_page',
      },
    );

    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('App Information'),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Forma Training App'),
              SizedBox(height: 8),
              Text('Version: 1.0.0 (Beta)'),
              SizedBox(height: 8),
              Text('Build: Development'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _handleReportBug(BuildContext context) {
    LoggerService.logUserAction(
      action: 'settings_item_tapped',
      feature: 'profile',
      context: {
        'setting_item': 'report_bug',
        'access_method': 'settings_page',
      },
    );

    _showComingSoonSnackBar(context, 'Bug reporting');
  }

  void _showComingSoonSnackBar(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature will be available soon'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}