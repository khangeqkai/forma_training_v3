import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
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
              size: 16,
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
            ),
            label: Text(
              'Clear',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                fontSize: 14,
              ),
            ),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        
        const SizedBox(height: 16),
        
        // Back to email button
        TextButton(
          onPressed: authState.isLoading ? null : _handleBackToEmail,
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.arrow_back, size: 16),
              SizedBox(width: 4),
              Text('Change Email'),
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