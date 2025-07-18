import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/theme/spacing.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../controllers/profile_controller.dart';
import '../pages/settings_page.dart';
import '../pages/help_support_page.dart';
import '../pages/profile_edit_page.dart';
import '../../../home/presentation/pages/device_settings_page.dart';
import 'profile_menu_item_widget.dart';

class ProfileMenuListWidget extends ConsumerWidget {
  const ProfileMenuListWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final profileState = ref.watch(profileControllerProvider);

    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: AppEdgeInsets.md,
            child: Text(
              'Settings & More',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ProfileMenuItemWidget(
            icon: Icons.edit_outlined,
            title: 'Edit Profile',
            subtitle: 'Update your personal information',
            onTap: () => _handleEditProfile(context, ref),
          ),
          _buildDivider(context),
          ProfileMenuItemWidget(
            icon: Icons.bluetooth_outlined,
            title: 'Device Settings',
            subtitle: 'BLE device connection and testing',
            onTap: () => _handleDeviceSettings(context, ref),
          ),
          _buildDivider(context),
          ProfileMenuItemWidget(
            icon: Icons.settings_outlined,
            title: 'Settings',
            subtitle: 'App preferences and units',
            onTap: () => _handleSettings(context, ref),
          ),
          _buildDivider(context),
          ProfileMenuItemWidget(
            icon: Icons.straighten,
            title: 'Unit System',
            subtitle: profileState.isMetricUnits ? 'Metric (kg, cm)' : 'Imperial (lbs, ft)',
            onTap: () => _handleToggleUnits(ref),
            showTrailingIcon: false,
            trailing: Switch(
              value: profileState.isMetricUnits,
              onChanged: (_) => _handleToggleUnits(ref),
            ),
          ),
          _buildDivider(context),
          ProfileMenuItemWidget(
            icon: Icons.help_outline,
            title: 'Help & Support',
            subtitle: 'FAQs and contact information',
            onTap: () => _handleHelpSupport(context, ref),
          ),
          _buildDivider(context),
          ProfileMenuItemWidget(
            icon: Icons.logout_outlined,
            title: 'Sign Out',
            subtitle: 'Sign out of your account',
            iconColor: theme.colorScheme.error,
            onTap: () => _handleSignOut(context, ref),
          ),
        ],
      ),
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

  void _handleEditProfile(BuildContext context, WidgetRef ref) {
    LoggerService.logUserAction(
      action: 'menu_item_tapped',
      feature: 'profile',
      context: {
        'menu_item': 'edit_profile',
        'access_method': 'profile_menu',
      },
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfileEditPage(),
      ),
    );
  }

  void _handleDeviceSettings(BuildContext context, WidgetRef ref) {
    LoggerService.logUserAction(
      action: 'menu_item_tapped',
      feature: 'profile',
      context: {
        'menu_item': 'device_settings',
        'access_method': 'profile_menu',
      },
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const DeviceSettingsPage(),
      ),
    );
  }

  void _handleSettings(BuildContext context, WidgetRef ref) {
    LoggerService.logUserAction(
      action: 'menu_item_tapped',
      feature: 'profile',
      context: {
        'menu_item': 'settings',
        'access_method': 'profile_menu',
      },
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SettingsPage(),
      ),
    );
  }

  void _handleToggleUnits(WidgetRef ref) {
    LoggerService.logUserAction(
      action: 'unit_system_toggled',
      feature: 'profile',
      context: {
        'current_unit': ref.read(profileControllerProvider).isMetricUnits ? 'metric' : 'imperial',
        'access_method': 'profile_menu',
      },
    );

    ref.read(profileControllerProvider.notifier).toggleUnits();
  }

  void _handleHelpSupport(BuildContext context, WidgetRef ref) {
    LoggerService.logUserAction(
      action: 'menu_item_tapped',
      feature: 'profile',
      context: {
        'menu_item': 'help_support',
        'access_method': 'profile_menu',
      },
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const HelpSupportPage(),
      ),
    );
  }

  void _handleSignOut(BuildContext context, WidgetRef ref) {
    LoggerService.logUserAction(
      action: 'sign_out_requested',
      feature: 'profile',
      context: {
        'access_method': 'profile_menu',
      },
    );

    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Sign Out'),
          content: const Text('Are you sure you want to sign out?'),
          actions: [
            TextButton(
              onPressed: () {
                LoggerService.logUserAction(
                  action: 'sign_out_cancelled',
                  feature: 'profile',
                  context: {
                    'access_method': 'profile_menu',
                  },
                );
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _performSignOut(context, ref);
              },
              child: Text(
                'Sign Out',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _performSignOut(BuildContext context, WidgetRef ref) async {
    try {
      // Show loading indicator
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 16),
                Text('Signing out...'),
              ],
            ),
            duration: Duration(seconds: 10),
          ),
        );
      }

      await ref.read(authControllerProvider.notifier).signOut();
      final authState = ref.read(authControllerProvider);

      if (context.mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();

        if (authState.error != null) {
          LoggerService.logError(
            action: 'sign_out_failed',
            feature: 'profile',
            errorMessage: 'Sign out failed',
            error: authState.error,
          );

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to sign out: ${authState.error}'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        } else {
          LoggerService.logBusinessEvent(
            event: 'user_signed_out_success',
            feature: 'profile',
            result: 'success',
            context: {
              'access_method': 'profile_menu',
            },
          );

          // Reset profile state
          ref.read(profileControllerProvider.notifier).reset();
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Successfully signed out'),
            ),
          );
        }
      }
    } catch (e) {
      LoggerService.logError(
        action: 'sign_out_unexpected_error',
        feature: 'profile',
        errorMessage: 'Unexpected error during sign out',
        error: e,
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unexpected error: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}