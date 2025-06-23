import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/icon_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../controllers/auth_controller.dart';

class OtpNavigationSection extends ConsumerWidget {
  const OtpNavigationSection({
    super.key,
    required this.onBackToEmail,
    required this.onClearOtp,
    required this.showClearButton,
  });

  final VoidCallback onBackToEmail;
  final VoidCallback onClearOtp;
  final bool showClearButton;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    
    return Column(
      children: [
        // Clear OTP button - only show if there's any input
        if (showClearButton)
          TextButton.icon(
            onPressed: _handleClearOtp,
            icon: Icon(
              Icons.clear_all,
              size: AppIconSizes.small,
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
            ),
            label: Text(
              AppStrings.clear,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md - AppSpacing.xs,
                vertical: AppSpacing.xs,
              ),
              minimumSize: const Size.square(0),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        
        AppSizedBox.heightMd,
        
        // Back to email button
        TextButton(
          onPressed: authState.isLoading ? null : _handleBackToEmail,
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.arrow_back,
                size: AppIconSizes.small,
              ),
              AppSizedBox.widthXs,
              Text(
                AppStrings.changeEmail,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _handleClearOtp() {
    LoggerService.info('OtpNavigationSection: Clear OTP inputs');
    HapticFeedback.vibrate();
    onClearOtp();
  }

  void _handleBackToEmail() {
    LoggerService.info('OtpNavigationSection: Back to email button pressed');
    HapticFeedback.selectionClick();
    onBackToEmail();
  }
}