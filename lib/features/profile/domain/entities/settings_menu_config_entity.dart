import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/services/settings_dialog_service.dart';
import '../../presentation/controllers/profile_controller.dart';

class SettingsMenuSection {
  final String title;
  final List<SettingsMenuItem> items;

  const SettingsMenuSection({
    required this.title,
    required this.items,
  });
}

class SettingsMenuItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showTrailingIcon;

  const SettingsMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
    this.showTrailingIcon = true,
  });
}

class SettingsMenuConfig {
  static List<SettingsMenuSection> getSections(
    BuildContext context,
    WidgetRef ref,
    bool isMetricUnits,
  ) {
    return [
      SettingsMenuSection(
        title: 'Units & Display',
        items: [
          SettingsMenuItem(
            icon: Icons.straighten,
            title: 'Unit System',
            subtitle: isMetricUnits ? 'Metric (kg, cm)' : 'Imperial (lbs, ft)',
            onTap: () => _handleToggleUnits(ref),
            trailing: Switch(
              value: isMetricUnits,
              onChanged: (_) => _handleToggleUnits(ref),
            ),
            showTrailingIcon: false,
          ),
          SettingsMenuItem(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            subtitle: 'Manage app notifications',
            onTap: () => SettingsDialogService.showNotificationsDialog(context),
          ),
          SettingsMenuItem(
            icon: Icons.palette_outlined,
            title: 'Theme',
            subtitle: 'Appearance and theme settings',
            onTap: () => SettingsDialogService.showThemeDialog(context),
          ),
          SettingsMenuItem(
            icon: Icons.language_outlined,
            title: 'Language',
            subtitle: 'Change app language',
            onTap: () => SettingsDialogService.showLanguageDialog(context),
          ),
        ],
      ),
      SettingsMenuSection(
        title: 'Data & Storage',
        items: [
          SettingsMenuItem(
            icon: Icons.download_outlined,
            title: 'Export Data',
            subtitle: 'Download your training data',
            onTap: () => SettingsDialogService.showExportDataDialog(context),
          ),
          SettingsMenuItem(
            icon: Icons.delete_outline,
            title: 'Clear Cache',
            subtitle: 'Free up storage space',
            onTap: () => SettingsDialogService.showClearCacheDialog(context),
          ),
          SettingsMenuItem(
            icon: Icons.refresh,
            title: 'Reset Database',
            subtitle: 'Apply new schema changes (Development)',
            onTap: () => SettingsDialogService.showResetDatabaseDialog(context),
          ),
        ],
      ),
      SettingsMenuSection(
        title: 'Legal',
        items: [
          SettingsMenuItem(
            icon: Icons.description_outlined,
            title: 'Terms of Service',
            subtitle: 'View our terms of service',
            onTap: () => SettingsDialogService.showTermsOfServiceDialog(context),
          ),
          SettingsMenuItem(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            subtitle: 'View our privacy policy',
            onTap: () => SettingsDialogService.showPrivacyPolicyDialog(context),
          ),
        ],
      ),
      SettingsMenuSection(
        title: 'About',
        items: [
          SettingsMenuItem(
            icon: Icons.info_outline,
            title: 'App Version',
            subtitle: '1.0.0 (Beta)',
            onTap: () => SettingsDialogService.showAppInfoDialog(context),
            showTrailingIcon: false,
          ),
          SettingsMenuItem(
            icon: Icons.bug_report_outlined,
            title: 'Report a Bug',
            subtitle: 'Help us improve the app',
            onTap: () => SettingsDialogService.showReportBugDialog(context),
          ),
        ],
      ),
    ];
  }

  static void _handleToggleUnits(WidgetRef ref) {
    ref.read(profileControllerProvider.notifier).toggleUnits();
  }
}