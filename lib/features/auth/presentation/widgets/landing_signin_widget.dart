import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/form_validators.dart';
import '../../domain/services/otp_processing_service.dart';
import '../controllers/auth_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../auth_strings.dart';

class LandingSigninWidget extends ConsumerStatefulWidget {
  const LandingSigninWidget({super.key});

  @override
  ConsumerState<LandingSigninWidget> createState() =>
      _LandingSigninWidgetState();
}

class _LandingSigninWidgetState extends ConsumerState<LandingSigninWidget> {
  // Layout from the landing design, on the 8px grid.
  static const double _logoWidth = 184;
  static const double _logoHeight = 32;
  static const double _taglineWidth = 264;
  static const double _formGap = 72;
  static const double _formInset = 40;
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isDisposed = false;
  String? _emailError;

  @override
  void dispose() {
    _isDisposed = true;
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/hooker_mountain_background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.transparent,
                AppColors.backgroundTop
                    .withValues(alpha: AppOpacity.x70),
                AppColors.backgroundTop,
              ],
              stops: const [0.0, 0.657, 0.816, 1.0],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                SizedBox(
                    height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xxl)),
                // Forma Logo
                Container(
                  width: ResponsiveUtils.responsiveSpacing(context, _logoWidth),
                  height: ResponsiveUtils.responsiveSpacing(context, _logoHeight),
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/forma_banner.png'),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const Spacer(),
                // Progress indicators
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Active progress dot
                      Container(
                        width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xxl),
                        height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                        decoration: BoxDecoration(
                          color:
                              AppColors.accent,
                          borderRadius: BorderRadius.circular(AppBorderRadius.full),
                        ),
                      ),
                      SizedBox(
                          width:
                              ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                      // Inactive progress dot 1
                      Container(
                        width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xxl),
                        height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                        decoration: BoxDecoration(
                          color:
                              AppColors.disabled,
                          borderRadius: BorderRadius.circular(AppBorderRadius.full),
                        ),
                      ),
                      SizedBox(
                          width:
                              ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                      // Inactive progress dot 2
                      Container(
                        width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xxl),
                        height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                        decoration: BoxDecoration(
                          color:
                              AppColors.disabled,
                          borderRadius: BorderRadius.circular(AppBorderRadius.full),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                    height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                // Main text
                SizedBox(
                  width: ResponsiveUtils.responsiveSpacing(context, _taglineWidth),
                  child: Text(
                    AuthStrings.tagline,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                ),
                SizedBox(
                    height: ResponsiveUtils.responsiveSpacing(context, _formGap)),
                // Email validation error display
                if (_emailError != null)
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal:
                            ResponsiveUtils.responsiveSpacing(context, _formInset)),
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal:
                            ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                        vertical:
                            ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .error
                            .withValues(alpha: AppOpacity.x10),
                        borderRadius: BorderRadius.circular(
                            ResponsiveUtils.responsiveBorderRadius(
                                context, AppBorderRadius.sm)),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.error,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        _emailError!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.error,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                  ),
                if (_emailError != null)
                  SizedBox(
                      height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                // Email input section
                Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal:
                          ResponsiveUtils.responsiveSpacing(context, _formInset)),
                  child: Form(
                    key: _formKey,
                    child: Container(
                      height: ResponsiveUtils.responsiveButtonHeight(context),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundTop
                            .withValues(alpha: AppOpacity.x10),
                        borderRadius: BorderRadius.circular(
                            ResponsiveUtils.responsiveBorderRadius(
                                context, AppBorderRadius.lg)),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.primary,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          // Email input
                          Expanded(
                            child: Container(
                              padding: EdgeInsets.only(
                                  left: ResponsiveUtils.responsiveSpacing(
                                      context, AppSpacing.md)),
                              child: TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _handleSendOtp(),
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                    ),
                                decoration: InputDecoration(
                                  hintText: AuthStrings.email,
                                  hintStyle: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w500,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary
                                            .withValues(alpha: AppOpacity.x70),
                                      ),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                ),
                                validator: null,
                                enabled: !authState.isLoading,
                                onChanged: (value) {
                                  if (mounted) {
                                    setState(() {
                                      _emailError =
                                          null; // Clear error when user types
                                    });
                                  }
                                },
                              ),
                            ),
                          ),
                          // Let's go button
                          GestureDetector(
                            onTap: authState.isLoading ? null : _handleSendOtp,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: ResponsiveUtils.responsiveSpacing(
                                      context, AppSpacing.md)),
                              child: authState.isLoading
                                  ? SizedBox(
                                      width: ResponsiveUtils.responsiveIconSize(
                                          context, AppIconSizes.md),
                                      height:
                                          ResponsiveUtils.responsiveIconSize(
                                              context, AppIconSizes.md),
                                      child: const CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          AppColors.accent,
                                        ),
                                      ),
                                    )
                                  : Text(
                                      AuthStrings.letsGo,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.accent,
                                          ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                    height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleSendOtp() {
    if (_isDisposed) return;

    // Dismiss keyboard
    FocusScope.of(context).unfocus();

    // Custom email validation
    final email = _emailController.text.trim();
    final validationError = FormValidators.validateEmail(email);

    if (validationError != null) {
      if (mounted) {
        setState(() {
          _emailError = validationError;
        });
      }
      return;
    }

    // Clear any existing error
    if (mounted) {
      setState(() {
        _emailError = null;
      });
    }

    // Add timeout handling for send OTP operation
    OtpProcessingService.withTimeout(
      operation: ref.read(authControllerProvider.notifier).sendOtp(email),
      timeout: AppDurations.timeout,
      operationName: 'Send OTP',
    ).catchError((error) {
      if (mounted && !_isDisposed) {
        // Handle timeout specifically
        if (error is TimeoutException) {
          // The controller will handle showing the timeout error message
        }
      }
    });
  }
}
