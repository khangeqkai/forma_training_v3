import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/account_deletion_controller.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_strings.dart';
import '../profile_strings.dart';

class AccountDeletionConfirmationDialog extends ConsumerStatefulWidget {
  const AccountDeletionConfirmationDialog({super.key});

  @override
  ConsumerState<AccountDeletionConfirmationDialog> createState() =>
      _AccountDeletionConfirmationDialogState();
}

class _AccountDeletionConfirmationDialogState extends ConsumerState<AccountDeletionConfirmationDialog> {
  final TextEditingController _textController = TextEditingController();
  bool _isValid = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _updateValidation(String text) {
    final isValid = text.trim().toLowerCase() == 'delete me';
    if (isValid != _isValid) {
      setState(() {
        _isValid = isValid;
      });
    }
    // Still update Riverpod state but don't rebuild based on it
    ref.read(accountDeletionControllerProvider.notifier).updateConfirmationText(text);
  }

  @override
  Widget build(BuildContext context) {
    // Only watch the error and the delete in progress, not the typed text
    final error = ref.watch(accountDeletionControllerProvider.select((state) => state.error));
    final isDeleting = ref.watch(
        accountDeletionControllerProvider.select((state) => state.isLoading));
    final colorScheme = Theme.of(context).colorScheme;
    
    // Back closes it like Cancel: the dialogs open on a flag change, so a
    // flag left set would stop Profile Deletion from opening again.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || isDeleting) return;
        ref.read(accountDeletionControllerProvider.notifier).hideDialogs();
        Navigator.of(context).pop();
      },
      child: GlassDialog(
      minHeight: AppComponentHeights.dialogMinimum,
      maxHeight: MediaQuery.of(context).size.height * 0.75,
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
            // Warning Icon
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
                Icons.warning_outlined,
                color: colorScheme.error,
                size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
              ),
            ),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            
            // Title
            Text(
              ProfileStrings.deleteAccount,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: colorScheme.error,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            
            // Warning Text
            Text(
              ProfileStrings.thisActionCannotBeReversed,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: AppOpacity.x80),
              ),
              textAlign: TextAlign.center,
            ),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            
            // Confirmation Text Input
            Text(
              ProfileStrings.typeDeleteMeToConfirm,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            
            TextFormField(
              controller: _textController,
              onChanged: _updateValidation,
              decoration: InputDecoration(
                hintText: ProfileStrings.deleteMe,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                  borderSide: BorderSide(color: colorScheme.outline),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                  borderSide: BorderSide(color: colorScheme.outline),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                  borderSide: BorderSide(color: colorScheme.error, width: 2),
                ),
                filled: true,
                fillColor: colorScheme.surface.withValues(alpha: AppOpacity.x80),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                  vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                ),
              ),
            ),
            
            // Error Message
            if (error != null) ...[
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
                  error,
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
                    onPressed: isDeleting
                        ? null
                        : () {
                            ref.read(accountDeletionControllerProvider.notifier).hideDialogs();
                            Navigator.of(context).pop();
                          },
                    child: const Text(AppStrings.cancel),
                  ),
                ),
                
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                
                // Typing "delete me" is the confirmation: this deletes
                Expanded(
                  child: FilledButton(
                    onPressed: _isValid && !isDeleting
                        ? () async {
                            await ref
                                .read(accountDeletionControllerProvider.notifier)
                                .deleteAccount();
                            // Close only on success: read the fresh state so
                            // a failure stays on screen
                            if (context.mounted &&
                                ref.read(accountDeletionControllerProvider).error == null) {
                              Navigator.of(context).pop();
                            }
                          }
                        : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.error,
                      foregroundColor: colorScheme.onError,
                      disabledBackgroundColor: colorScheme.outline.withValues(alpha: AppOpacity.x30),
                    ),
                    child: isDeleting
                        ? SizedBox.square(
                            dimension: AppSpacing.md,
                            child: CircularProgressIndicator(
                              strokeWidth: AppBorderWidth.thick,
                              color: colorScheme.onError,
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
      ),
    ));
  }
}