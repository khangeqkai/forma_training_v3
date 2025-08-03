import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/colors.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../controllers/profile_controller.dart';
import '../../../home/presentation/pages/device_settings_page.dart';
import '../../../training_devices/presentation/pages/device_list_page.dart';
import '../../../device/presentation/controllers/device_controller.dart';

class ProfileMenuListWidget extends ConsumerWidget {
  const ProfileMenuListWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final profileState = ref.watch(profileControllerProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSettingsCard(
          context: context,
          icon: Icons.fitness_center_outlined,
          title: 'My Devices',
          onTap: () => _handleMyDevices(context, ref),
        ),
        AppSizedBox.heightMd,
        _buildSettingsCard(
          context: context,
          icon: Icons.bluetooth_outlined,
          title: 'Due Settings',
          onTap: () => _handleDeviceSettings(context, ref),
        ),
        AppSizedBox.heightMd,
        _buildSettingsCard(
          context: context,
          icon: Icons.straighten,
          title: 'Unit System',
          subtitle: profileState.isMetricUnits
              ? 'Metric (kg, cm)'
              : 'Imperial (lbs, ft)',
          onTap: () => _handleToggleUnits(ref),
          trailing: Switch(
            value: profileState.isMetricUnits,
            onChanged: (_) => _handleToggleUnits(ref),
          ),
        ),
        AppSizedBox.heightMd,
        _buildSettingsCard(
          context: context,
          icon: Icons.logout_outlined,
          title: 'Sign Out',
          iconColor: theme.colorScheme.error,
          onTap: () => _handleSignOut(context, ref),
        ),
      ],
    );
  }

  Widget _buildSettingsCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    Color? iconColor,
    Widget? trailing,
  }) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.glassOverlay,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    // Left icon
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (iconColor ?? theme.colorScheme.primary)
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        icon,
                        color: iconColor ?? theme.colorScheme.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Title and subtitle
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w400,
                              fontSize: 20,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    // Trailing widget or chevron
                    if (trailing != null)
                      trailing
                    else
                      Transform.rotate(
                        angle: 90 * 3.14159 / 180, // 90 degrees in radians
                        child: Icon(
                          Icons.keyboard_arrow_right,
                          color: Colors.white.withValues(alpha: 0.6),
                          size: 24,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleMyDevices(BuildContext context, WidgetRef ref) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const DeviceListPage(),
      ),
    );
  }

  void _handleDeviceSettings(BuildContext context, WidgetRef ref) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const DeviceSettingsPage(),
      ),
    ).then((_) {
      // Refresh battery levels when returning from Device Settings
      if (context.mounted) {
        ref.read(deviceControllerProvider.notifier).refreshBatteryLevels();
      }
    });
  }

  void _handleToggleUnits(WidgetRef ref) {
    ref.read(profileControllerProvider.notifier).toggleUnits();
  }

  void _handleSignOut(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Sign Out'),
          content: const Text('Are you sure you want to sign out?'),
          actions: [
            TextButton(
              onPressed: () {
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to sign out: ${authState.error}',
                style: TextStyle(color: Theme.of(context).colorScheme.onError),
              ),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        } else {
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
      if (context.mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to sign out: ${e.toString()}',
              style: TextStyle(color: Theme.of(context).colorScheme.onError),
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}
