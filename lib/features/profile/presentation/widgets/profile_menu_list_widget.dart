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
import '../../../../core/widgets/glass_panel.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_strings.dart';
import '../profile_strings.dart';
import '../../../../core/widgets/list_group.dart';
import 'unit_toggle_widget.dart';
import '../../../../core/widgets/glass_dialog_route.dart';
import '../../../stats/presentation/pages/your_numbers_page.dart';
import '../../../stats/presentation/providers/stats_providers.dart';
import '../../../stats/presentation/utils/stats_format.dart';

class ProfileMenuListWidget extends ConsumerWidget {
  const ProfileMenuListWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(profileControllerProvider);

    // Opens the deletion dialog when the controller asks for it
    ref.listen<AccountDeletionStateEntity>(accountDeletionControllerProvider, (previous, next) {
      if (next.showFirstDialog && previous?.showFirstDialog != true) {
        showGlassDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) => const AccountDeletionConfirmationDialog(),
        );
      }
    });

    final sensorConnected = ref.watch(deviceControllerProvider
        .select((state) => state.connectedDevices.isNotEmpty));
    final totals = ref.watch(lifetimeTotalsProvider).valueOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListGroup(
          label: ProfileStrings.trainingGroup,
          children: [
            ListRow(
              icon: Icons.insights_outlined,
              title: ProfileStrings.yourNumbersMenu,
              subtitle: totals != null && totals.hasTraining
                  ? ProfileStrings.yourNumbersSubtitle(
                      StatsFormat.duration(totals.secondsUnderLoad))
                  : null,
              onTap: () => YourNumbersPage.open(context),
            ),
            ListRow(
              icon: Icons.straighten,
              title: ProfileStrings.edgesAndBoardsMenu,
              onTap: () => _handleMyDevices(context, ref),
            ),
            ListRow(
              icon: Icons.bluetooth_outlined,
              title: ProfileStrings.formaSensorMenu,
              subtitle: sensorConnected
                  ? ProfileStrings.sensorConnected
                  : ProfileStrings.sensorNotConnected,
              onTap: () => _handleDeviceSettings(context, ref),
            ),
          ],
        ),
        AppSizedBox.heightLg,
        const ListGroup(
          label: ProfileStrings.preferencesGroup,
          children: [
            ListRow(
              icon: Icons.scale_outlined,
              title: ProfileStrings.unitsMenu,
              trailing: UnitToggleWidget(),
            ),
          ],
        ),
        AppSizedBox.heightLg,
        ListGroup(
          label: ProfileStrings.accountGroup,
          children: [
            ListRow(
              icon: Icons.logout_outlined,
              title: ProfileStrings.signOutMenu,
              onTap: () => _handleSignOut(context, ref),
            ),
            ListRow(
              icon: Icons.delete_forever_outlined,
              title: ProfileStrings.deleteAccountMenu,
              destructive: true,
              onTap: () => _handleAccountDeletion(context, ref),
            ),
          ],
        ),
      ],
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
    showGlassDialog<void>(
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
    // Success needs no message: the sign-in screen shows it
    if (error != null) {
      SnackBarService.showError(context, ProfileStrings.signOutFailed(error));
    }
  }
}
