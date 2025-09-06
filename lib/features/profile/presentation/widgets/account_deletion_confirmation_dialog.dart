import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../controllers/account_deletion_controller.dart';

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
    // Only watch for error state, not the entire state to prevent rebuilds
    final error = ref.watch(accountDeletionControllerProvider.select((state) => state.error));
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
                minHeight: 300,
                maxHeight: MediaQuery.of(context).size.height * 0.75,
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
                            colorScheme.errorContainer.withValues(alpha: 0.3),
                            colorScheme.error.withValues(alpha: 0.2),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.warning_outlined,
                        color: colorScheme.error,
                        size: ResponsiveUtils.responsiveIconSize(context, 32),
                      ),
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                    
                    // Title
                    Text(
                      'Delete Account',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: colorScheme.error,
                        fontWeight: FontWeight.bold,
                        fontSize: (Theme.of(context).textTheme.headlineSmall?.fontSize ?? 20) *
                            ResponsiveUtils.responsiveFontScale(context),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                    
                    // Warning Text
                    Text(
                      'This action cannot be reversed. All your data will be permanently deleted including:\n\n• Profile information\n• Training sessions\n• Device settings\n• All personal data',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.8),
                        fontSize: (Theme.of(context).textTheme.bodyMedium?.fontSize ?? 14) *
                            ResponsiveUtils.responsiveFontScale(context),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                    
                    // Confirmation Text Input
                    Text(
                      'Type "delete me" to confirm:',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                        fontSize: (Theme.of(context).textTheme.titleMedium?.fontSize ?? 16) *
                            ResponsiveUtils.responsiveFontScale(context),
                      ),
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                    
                    TextFormField(
                      controller: _textController,
                      onChanged: _updateValidation,
                      decoration: InputDecoration(
                        hintText: 'delete me',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colorScheme.outline),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colorScheme.outline),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colorScheme.error, width: 2),
                        ),
                        filled: true,
                        fillColor: colorScheme.surface.withValues(alpha: 0.8),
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
                          color: colorScheme.errorContainer.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: colorScheme.error.withValues(alpha: 0.5),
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
                            onPressed: () {
                              ref.read(accountDeletionControllerProvider.notifier).hideDialogs();
                              Navigator.of(context).pop();
                            },
                            child: const Text('Cancel'),
                          ),
                        ),
                        
                        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                        
                        // Confirm Button
                        Expanded(
                          child: FilledButton(
                            onPressed: _isValid
                                ? () {
                                    Navigator.of(context).pop();
                                    ref.read(accountDeletionControllerProvider.notifier).proceedToSecondDialog();
                                  }
                                : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: colorScheme.error,
                              foregroundColor: colorScheme.onError,
                              disabledBackgroundColor: colorScheme.outline.withValues(alpha: 0.3),
                            ),
                            child: const Text('Confirm'),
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
      ),
    );
  }
}