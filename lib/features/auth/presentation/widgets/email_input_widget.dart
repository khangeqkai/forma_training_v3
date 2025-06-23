import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/utils/form_validators.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/icon_sizes.dart';
import '../../../../core/theme/durations.dart';
import '../../../../core/theme/component_heights.dart';
import '../../../../core/constants/app_strings.dart';
import '../../domain/services/otp_processing_service.dart';
import '../controllers/auth_controller.dart';

class EmailInputWidget extends ConsumerStatefulWidget {
  const EmailInputWidget({super.key});
  
  @override
  ConsumerState<EmailInputWidget> createState() => _EmailInputWidgetState();
}

class _EmailInputWidgetState extends ConsumerState<EmailInputWidget> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isDisposed = false;
  
  @override
  void dispose() {
    _isDisposed = true;
    _emailController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _handleSendOtp(),
            decoration: InputDecoration(
              labelText: AppStrings.email,
              hintText: AppStrings.enterEmailAddress,
              border: const OutlineInputBorder(
                borderRadius: AppBorderRadii.medium,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppBorderRadii.medium,
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppBorderRadii.medium,
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                  width: 2,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: AppBorderRadii.medium,
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: AppBorderRadii.medium,
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.error,
                  width: 2,
                ),
              ),
              prefixIcon: const Icon(
                Icons.email_outlined,
                size: AppIconSizes.large,
              ),
              suffixIcon: _emailController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.clear,
                        size: AppIconSizes.medium,
                      ),
                      onPressed: () {
                        _emailController.clear();
                        if (mounted) setState(() {});
                      },
                    )
                  : null,
            ),
            validator: FormValidators.validateEmail,
            enabled: !authState.isLoading,
            onChanged: (value) {
              if (mounted) setState(() {}); // Rebuild to show/hide clear button
            },
          ),
          AppSizedBox.heightMd,
          SizedBox(
            width: double.infinity,
            height: AppComponentHeights.buttonLarge,
            child: ElevatedButton(
              onPressed: authState.isLoading ? null : _handleSendOtp,
              style: ElevatedButton.styleFrom(
                shape: const RoundedRectangleBorder(
                  borderRadius: AppBorderRadii.large,
                ),
                elevation: 0,
              ),
              child: authState.isLoading
                  ? SizedBox(
                      height: AppIconSizes.medium,
                      width: AppIconSizes.medium,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                    )
                  : Text(
                      AppStrings.sendCode,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
  
  
  void _handleSendOtp() {
    if (_isDisposed) return;
    
    LoggerService.info('EmailInputWidget: Send OTP button pressed');
    
    // Dismiss keyboard
    FocusScope.of(context).unfocus();
    
    if (_formKey.currentState?.validate() == true) {
      final email = _emailController.text.trim();
      LoggerService.info('EmailInputWidget: Sending OTP to $email with timeout handling');
      
      // Add timeout handling for send OTP operation
      OtpProcessingService.withTimeout(
        operation: ref.read(authControllerProvider.notifier).sendOtp(email),
        timeout: AppDurations.timeout,
        operationName: 'Send OTP',
      ).catchError((error) {
        if (mounted && !_isDisposed) {
          LoggerService.error('EmailInputWidget: Failed to send OTP', error);
          
          // Handle timeout specifically
          if (error is TimeoutException) {
            LoggerService.warning('EmailInputWidget: Send OTP request timed out');
            // The controller will handle showing the timeout error message
          }
        }
      });
    } else {
      LoggerService.info('EmailInputWidget: Email validation failed');
    }
  }
}