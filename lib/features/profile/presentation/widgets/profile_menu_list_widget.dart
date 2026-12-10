import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../controllers/profile_controller.dart';
import 'unsynced_changes_dialog.dart';
import '../controllers/account_deletion_controller.dart';
import '../../domain/entities/account_deletion_state_entity.dart';
import '../../../home/presentation/pages/device_settings_page.dart';
import '../../../training_devices/presentation/pages/device_list_page.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import 'account_deletion_confirmation_dialog.dart';
import 'account_deletion_final_dialog.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_strings.dart';
import '../profile_strings.dart';
import '../../../../core/widgets/glass_card.dart';

class ProfileMenuListWidget extends ConsumerWidget {
  const ProfileMenuListWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    ref.watch(profileControllerProvider);

    // Listen for dialog state changes and show appropriate dialog
    ref.listen<AccountDeletionStateEntity>(accountDeletionControllerProvider, (previous, next) {
      // Only trigger dialogs when the state actually changes, not on text updates
      if (previous != null && 
          (previous.showFirstDialog != next.showFirstDialog || 
           previous.showSecondDialog != next.showSecondDialog)) {
        
        if (next.showFirstDialog && !next.showSecondDialog) {
          showDialog<void>(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext context) => const AccountDeletionConfirmationDialog(),
          );
        } else if (next.showSecondDialog && !next.showFirstDialog) {
          showDialog<void>(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext context) => const AccountDeletionFinalDialog(),
          );
        }
      } else if (previous == null) {
        // First time initialization
        if (next.showFirstDialog && !next.showSecondDialog) {
          showDialog<void>(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext context) => const AccountDeletionConfirmationDialog(),
          );
        } else if (next.showSecondDialog && !next.showFirstDialog) {
          showDialog<void>(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext context) => const AccountDeletionFinalDialog(),
          );
        }
      }
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSettingsCard(
          context: context,
          icon: Icons.local_offer_outlined,
          title: ProfileStrings.devicesMenu,
          onTap: () => _handleMyDevices(context, ref),
        ),
        AppSizedBox.heightMd,
        _buildSettingsCard(
          context: context,
          icon: Icons.bluetooth_outlined,
          title: ProfileStrings.deviceSettingsMenu,
          onTap: () => _handleDeviceSettings(context, ref),
        ),
        AppSizedBox.heightXl,
        _buildSettingsCard(
          context: context,
          icon: Icons.logout_outlined,
          title: ProfileStrings.signOutMenu,
          showChevron: false,
          onTap: () => _handleSignOut(context, ref),
        ),
        AppSizedBox.heightMd,
        _buildSettingsCard(
          context: context,
          icon: Icons.delete_forever_outlined,
          title: ProfileStrings.deleteAccountMenu,
          iconColor: theme.colorScheme.error,
          titleColor: theme.colorScheme.error,
          showChevron: false,
          onTap: () => _handleAccountDeletion(context, ref),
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
    Color? titleColor,
    Widget? trailing,
    bool isDisabled = false,
    bool showChevron = true,
  }) {
    final theme = Theme.of(context);

    return GlassCard(
      onTap: isDisabled ? null : onTap,
      padding: AppEdgeInsets.md,
      child: Row(
                  children: [
                    // Left icon
                    Icon(
                      icon,
                      color: isDisabled 
                          ? (iconColor ?? theme.colorScheme.primary).withValues(alpha: AppOpacity.x40)
                          : (iconColor ?? theme.colorScheme.primary),
                      size: AppIconSizes.md,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    // Title and subtitle
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: isDisabled 
                                  ? theme.colorScheme.primary.withValues(alpha: AppOpacity.x40)
                                  : (titleColor ?? theme.colorScheme.primary),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              subtitle,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: isDisabled 
                                    ? theme.colorScheme.primary.withValues(alpha: AppOpacity.x30)
                                    : theme.colorScheme.primary.withValues(alpha: AppOpacity.x70),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    // Trailing widget or chevron
                    if (trailing != null)
                      trailing
                    else if (showChevron)
                      Icon(
                        Icons.chevron_right,
                        color: isDisabled
                            ? theme.colorScheme.primary.withValues(alpha: AppOpacity.x20)
                            : theme.colorScheme.primary.withValues(alpha: AppOpacity.x60),
                        size: AppIconSizes.md,
                      ),
                  ],
                ),
    );
  }

  void _handleAccountDeletion(BuildContext context, WidgetRef ref) {
    ref.read(accountDeletionControllerProvider.notifier).showFirstDialog();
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
    // This dialog closes before sign-out starts, and signing out replaces the
    // profile page, so the rest runs on the root navigator's context, which
    // outlives both, and on the controller read now.
    final rootContext = Navigator.of(context, rootNavigator: true).context;
    final auth = ref.read(authControllerProvider.notifier);
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;
        
        return GlassDialog(
          minHeight: AppComponentHeights.dialogMinimum,
          maxHeight: MediaQuery.of(context).size.height * 0.8,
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
                        colorScheme.errorContainer.withValues(alpha: AppOpacity.x30),
                        colorScheme.error.withValues(alpha: AppOpacity.x20),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(AppBorderRadius.lg),
                  ),
                  child: Icon(
                    Icons.logout_outlined,
                    color: colorScheme.error,
                    size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
                  ),
                ),
                
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                
                // Title
                Text(
                  AppStrings.signOut,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                
                // Content
                Text(
                  ProfileStrings.areYouSureYouWant,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: AppOpacity.x80),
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
                        child: const Text(AppStrings.cancel),
                      ),
                    ),
                    
                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                    
                    // Sign Out Button
                    Expanded(
                      child: FilledButton(
                        onPressed: () async {
                          Navigator.of(context).pop();
                          await _performSignOut(rootContext, auth);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: colorScheme.error,
                          foregroundColor: colorScheme.onError,
                        ),
                        child: const Text(AppStrings.signOut),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _performSignOut(
      BuildContext context, AuthController auth) async {
    // Signing out clears this device's data, including changes that have not
    // uploaded yet, so the user decides about those first.
    final int unsynced;
    try {
      unsynced = await auth.unsyncedChangeCount();
    } catch (e) {
      if (context.mounted) {
        SnackBarService.showError(
            context, ProfileStrings.unsyncedCheckFailed(e));
      }
      return;
    }
    if (!context.mounted) return;
    if (unsynced > 0 &&
        !await UnsyncedChangesDialog.show(context, count: unsynced)) {
      return;
    }
    if (!context.mounted) return;

    SnackBarService.showLoading(
      context,
      ProfileStrings.signingOut,
      duration: const Duration(seconds: 10),
    );

    final error = await auth.signOut(discardUnsyncedChanges: unsynced > 0);

    if (!context.mounted) return;
    SnackBarService.hide(context);
    if (error != null) {
      SnackBarService.showError(context, ProfileStrings.signOutFailed(error));
    } else {
      SnackBarService.showSuccess(context, ProfileStrings.signedOut);
    }
  }
}
