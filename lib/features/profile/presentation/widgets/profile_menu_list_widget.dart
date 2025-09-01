import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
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
          icon: Icons.local_offer_outlined,
          title: 'Device Tags',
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
          subtitle: 'Coming Soon',
          onTap: () {}, // Disabled
          trailing: Opacity(
            opacity: 0.4,
            child: Switch(
              value: profileState.isMetricUnits,
              onChanged: null, // Disabled
            ),
          ),
          isDisabled: true,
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
    bool isDisabled = false,
  }) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
        child: Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              width: 0.5,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: isDisabled ? null : onTap,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    // Left icon
                    Icon(
                      icon,
                      color: isDisabled 
                          ? (iconColor ?? theme.colorScheme.primary).withValues(alpha: 0.4)
                          : (iconColor ?? theme.colorScheme.primary),
                      size: 20,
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
                              color: isDisabled 
                                  ? theme.colorScheme.primary.withValues(alpha: 0.4)
                                  : theme.colorScheme.primary,
                              fontWeight: FontWeight.w400,
                              fontSize: 20,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: isDisabled 
                                    ? theme.colorScheme.primary.withValues(alpha: 0.3)
                                    : theme.colorScheme.primary.withValues(alpha: 0.7),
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
                          color: isDisabled 
                              ? theme.colorScheme.primary.withValues(alpha: 0.2)
                              : theme.colorScheme.primary.withValues(alpha: 0.6),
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


  void _handleSignOut(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;
        
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(25),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: 420,
                    minHeight: 200,
                    maxHeight: MediaQuery.of(context).size.height * 0.8,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        colorScheme.primaryContainer.withValues(alpha: 0.9),
                        colorScheme.secondary.withValues(alpha: 0.9),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(25),
                    border: GradientBoxBorder(
                      gradient: LinearGradient(
                        colors: [
                          colorScheme.primary.withValues(alpha: 0.5),
                          colorScheme.secondaryContainer.withValues(alpha: 0.5),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      width: 2,
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Logout Icon
                        Container(
                          padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                colorScheme.errorContainer.withValues(alpha: 0.3),
                                colorScheme.error.withValues(alpha: 0.2),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            Icons.logout_outlined,
                            color: colorScheme.error,
                            size: ResponsiveUtils.responsiveIconSize(context, 32),
                          ),
                        ),
                        
                        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                        
                        // Title
                        Text(
                          'Sign Out',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                            fontSize: (Theme.of(context).textTheme.headlineSmall?.fontSize ?? 20) *
                                ResponsiveUtils.responsiveFontScale(context),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        
                        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                        
                        // Content
                        Text(
                          'Are you sure you want to sign out?',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.8),
                            fontSize: (Theme.of(context).textTheme.bodyMedium?.fontSize ?? 14) *
                                ResponsiveUtils.responsiveFontScale(context),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        
                        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                        
                        // Action Buttons
                        Row(
                          children: [
                            // Cancel Button
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('Cancel'),
                              ),
                            ),
                            
                            SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                            
                            // Sign Out Button
                            Expanded(
                              child: FilledButton(
                                onPressed: () async {
                                  Navigator.of(context).pop();
                                  await _performSignOut(context, ref);
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: colorScheme.error,
                                  foregroundColor: colorScheme.onError,
                                ),
                                child: const Text('Sign Out'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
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
