import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/widgets/consistent_back_button.dart';
import '../../../../powersync.dart';
import '../controllers/profile_controller.dart';
import '../widgets/profile_menu_item_widget.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileControllerProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Main content
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.md)),
                  child: Text(
                    'Settings',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: (Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.fontSize ??
                                  28) *
                              ResponsiveUtils.responsiveFontScale(context),
                        ),
                  ),
                ),
                // Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.md)),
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
                            _buildDivider(context),
                            ProfileMenuItemWidget(
                              icon: Icons.notifications_outlined,
                              title: 'Notifications',
                              subtitle: 'Manage app notifications',
                              onTap: () => _handleNotifications(context),
                            ),
                            _buildDivider(context),
                            ProfileMenuItemWidget(
                              icon: Icons.palette_outlined,
                              title: 'Theme',
                              subtitle: 'Appearance and theme settings',
                              onTap: () => _handleTheme(context),
                            ),
                            _buildDivider(context),
                            ProfileMenuItemWidget(
                              icon: Icons.language_outlined,
                              title: 'Language',
                              subtitle: 'Change app language',
                              onTap: () => _handleLanguage(context),
                            ),
                          ],
                        ),
                        AppSizedBox.heightLg,
                        _buildSection(
                          context: context,
                          title: 'Data & Storage',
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
                              icon: Icons.refresh,
                              title: 'Reset Database',
                              subtitle: 'Apply new schema changes (Development)',
                              onTap: () => _handleResetDatabase(context),
                            ),
                          ],
                        ),
                        AppSizedBox.heightLg,
                        _buildSection(
                          context: context,
                          title: 'Legal',
                          children: [
                            ProfileMenuItemWidget(
                              icon: Icons.description_outlined,
                              title: 'Terms of Service',
                              subtitle: 'View our terms of service',
                              onTap: () => _handleTermsOfService(context),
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
                ),
              ],
            ),
          ),
          // Standardized back button
          const StandardizedBackButton(),
        ],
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
    ref.read(profileControllerProvider.notifier).toggleUnits();
  }

  void _handleNotifications(BuildContext context) {
    _showComingSoonSnackBar(context, 'Notification settings');
  }

  void _handleTheme(BuildContext context) {
    _showComingSoonSnackBar(context, 'Theme selection');
  }

  void _handleLanguage(BuildContext context) {
    _showComingSoonSnackBar(context, 'Language selection');
  }

  void _handleExportData(BuildContext context) {
    _showComingSoonSnackBar(context, 'Data export');
  }

  void _handleClearCache(BuildContext context) {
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

  void _handleTermsOfService(BuildContext context) {
    _showComingSoonSnackBar(context, 'Terms of service');
  }

  void _handlePrivacyPolicy(BuildContext context) {
    _showComingSoonSnackBar(context, 'Privacy policy');
  }

  void _handleAppInfo(BuildContext context) {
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
    _showComingSoonSnackBar(context, 'Bug reporting');
  }

  void _handleResetDatabase(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Reset Database'),
          content: const Text(
            'This will reset the local database to apply new schema changes. All local data will be re-synced from the server. Continue?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final navigator = Navigator.of(context);
                final scaffoldMessenger = ScaffoldMessenger.of(context);
                
                navigator.pop();
                
                // Show loading indicator
                showDialog<void>(
                  context: context,
                  barrierDismissible: false,
                  builder: (BuildContext context) {
                    return const AlertDialog(
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('Resetting database...'),
                        ],
                      ),
                    );
                  },
                );
                
                try {
                  await resetDatabase();
                  navigator.pop(); // Close loading dialog
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(
                      content: Text('Database reset successfully! New schema applied.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                } catch (e) {
                  navigator.pop(); // Close loading dialog
                  scaffoldMessenger.showSnackBar(
                    SnackBar(
                      content: Text('Failed to reset database: $e'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );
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
