import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/account_deletion_controller.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_strings.dart';
import '../profile_strings.dart';

class AccountDeletionFinalDialog extends ConsumerWidget {
  const AccountDeletionFinalDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deletionState = ref.watch(accountDeletionControllerProvider);
    final colorScheme = Theme.of(context).colorScheme;
    
    // Back closes it like Cancel: the dialogs open on a flag change, so a
    // flag left set would stop Profile Deletion from opening again.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || deletionState.isLoading) return;
        ref.read(accountDeletionControllerProvider.notifier).hideDialogs();
        Navigator.of(context).pop();
      },
      child: GlassDialog(
      minHeight: AppComponentHeights.dialogMinimum,
      maxHeight: MediaQuery.of(context).size.height * 0.6,
      child: Padding(
        padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Critical Warning Icon
            Container(
              padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colorScheme.errorContainer.withValues(alpha: AppOpacity.x40),
                    colorScheme.error.withValues(alpha: AppOpacity.x30),
                  ],
                ),
                borderRadius: BorderRadius.circular(AppBorderRadius.lg),
              ),
              child: Icon(
                Icons.delete_forever_outlined,
                color: colorScheme.error,
                size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
              ),
            ),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            
            // Final Confirmation Title
            Text(
              ProfileStrings.areYouSure,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: colorScheme.error,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            
            // Final Warning
            Text(
              ProfileStrings.thisIsYourLastChance,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: AppOpacity.x80),
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            
            // Error Message
            if (deletionState.error != null) ...[
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                decoration: BoxDecoration(
                  color: colorScheme.errorContainer.withValues(alpha: AppOpacity.x80),
                  borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                  border: Border.all(
                    color: colorScheme.error.withValues(alpha: AppOpacity.x50),
                    width: 1,
                  ),
                ),
                child: Text(
                  deletionState.error!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onErrorContainer,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            
            // Action Buttons
            Row(
              children: [
                // Cancel Button
                Expanded(
                  child: OutlinedButton(
                    onPressed: deletionState.isLoading ? null : () {
                      ref.read(accountDeletionControllerProvider.notifier).hideDialogs();
                      Navigator.of(context).pop();
                    },
                    child: const Text(AppStrings.cancel),
                  ),
                ),
                
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                
                // Delete Button
                Expanded(
                  child: FilledButton(
                    onPressed: deletionState.isLoading
                        ? null
                        : () async {
                            await ref.read(accountDeletionControllerProvider.notifier).deleteAccount();

                            // Close dialog only if successful — read FRESH state,
                            // not the stale build-time snapshot, so failures surface.
                            if (context.mounted &&
                                ref.read(accountDeletionControllerProvider).error == null) {
                              Navigator.of(context).pop();
                            }
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.error,
                      foregroundColor: colorScheme.onError,
                    ),
                    child: deletionState.isLoading
                        ? SizedBox(
                            width: AppSpacing.md,
                            height: AppSpacing.md,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(colorScheme.onError),
                            ),
                          )
                        : const Text(ProfileStrings.yesDeleteForever),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ));
  }
}