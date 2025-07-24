import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/icon_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../controllers/auth_controller.dart';

class OtpResendSection extends ConsumerWidget {
  const OtpResendSection({
    super.key,
    required this.onResend,
  });

  final VoidCallback onResend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    return Container(
      padding: AppEdgeInsets.md,
      decoration: BoxDecoration(
        color: authState.canResendOtp
            ? Theme.of(context).colorScheme.surfaceContainer
            : Theme.of(context)
                .colorScheme
                .surfaceContainer
                .withValues(alpha: 0.5),
        borderRadius: AppBorderRadii.medium,
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            authState.canResendOtp ? Icons.refresh : Icons.timer,
            size: AppIconSizes.small,
            color: authState.canResendOtp
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.6),
          ),
          AppSizedBox.widthSm,
          TextButton(
            onPressed: authState.canResendOtp ? _handleResendOtp : null,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              authState.canResendOtp
                  ? AppStrings.resendCode
                  : '${AppStrings.resendIn} ${authState.otpCountdown}${AppStrings.seconds}',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: authState.canResendOtp
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                  ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleResendOtp() {
    HapticFeedback.selectionClick();
    onResend();
  }
}
