import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: authState.canResendOtp 
            ? Theme.of(context).colorScheme.surfaceContainer
            : Theme.of(context).colorScheme.surfaceContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            authState.canResendOtp ? Icons.refresh : Icons.timer,
            size: 18,
            color: authState.canResendOtp 
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: authState.canResendOtp ? _handleResendOtp : null,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              authState.canResendOtp
                  ? 'Resend Code'
                  : 'Resend in ${authState.otpCountdown}s',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: authState.canResendOtp 
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleResendOtp() {
    LoggerService.info('OtpResendSection: Resend OTP button pressed');
    HapticFeedback.selectionClick();
    onResend();
  }
}