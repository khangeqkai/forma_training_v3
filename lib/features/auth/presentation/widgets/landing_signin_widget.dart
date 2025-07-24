import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/form_validators.dart';
import '../../domain/services/otp_processing_service.dart';
import '../controllers/auth_controller.dart';
import '../../../../core/theme/durations.dart';
import '../../../../core/theme/responsive_helpers.dart';

class LandingSigninWidget extends ConsumerStatefulWidget {
  const LandingSigninWidget({super.key});

  @override
  ConsumerState<LandingSigninWidget> createState() =>
      _LandingSigninWidgetState();
}

class _LandingSigninWidgetState extends ConsumerState<LandingSigninWidget> {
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
                Theme.of(context)
                    .colorScheme
                    .primaryContainer
                    .withValues(alpha: 0.655),
                Theme.of(context).colorScheme.primaryContainer,
              ],
              stops: const [0.0, 0.657, 0.816, 1.0],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                SizedBox(
                    height: ResponsiveUtils.responsiveSpacing(context, 50)),
                // Forma Logo
                Container(
                  width: ResponsiveUtils.responsiveSpacing(context, 185),
                  height: ResponsiveUtils.responsiveSpacing(context, 29),
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/forma_logo_white.png'),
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
                        width: ResponsiveUtils.responsiveSpacing(context, 50),
                        height: ResponsiveUtils.responsiveSpacing(context, 10),
                        decoration: BoxDecoration(
                          color:
                              Theme.of(context).colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(40),
                        ),
                      ),
                      SizedBox(
                          width:
                              ResponsiveUtils.responsiveSpacing(context, 14)),
                      // Inactive progress dot 1
                      Container(
                        width: ResponsiveUtils.responsiveSpacing(context, 50),
                        height: ResponsiveUtils.responsiveSpacing(context, 10),
                        decoration: BoxDecoration(
                          color:
                              Theme.of(context).colorScheme.tertiaryContainer,
                          borderRadius: BorderRadius.circular(40),
                        ),
                      ),
                      SizedBox(
                          width:
                              ResponsiveUtils.responsiveSpacing(context, 14)),
                      // Inactive progress dot 2
                      Container(
                        width: ResponsiveUtils.responsiveSpacing(context, 50),
                        height: ResponsiveUtils.responsiveSpacing(context, 10),
                        decoration: BoxDecoration(
                          color:
                              Theme.of(context).colorScheme.tertiaryContainer,
                          borderRadius: BorderRadius.circular(40),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                    height: ResponsiveUtils.responsiveSpacing(context, 27)),
                // Main text
                SizedBox(
                  width: ResponsiveUtils.responsiveSpacing(context, 266),
                  child: Text(
                    'Track your training.\nAnywhere, anytime.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                          height: 1.2,
                          fontSize: (Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.fontSize ??
                                  20) *
                              ResponsiveUtils.responsiveFontScale(context),
                        ),
                  ),
                ),
                SizedBox(
                    height: ResponsiveUtils.responsiveSpacing(context, 74)),
                // Email validation error display
                if (_emailError != null)
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal:
                            ResponsiveUtils.responsiveSpacing(context, 43)),
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal:
                            ResponsiveUtils.responsiveSpacing(context, 20),
                        vertical:
                            ResponsiveUtils.responsiveSpacing(context, 12),
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .secondaryContainer
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(
                            ResponsiveUtils.responsiveBorderRadius(
                                context, 12)),
                        border: Border.all(
                          color:
                              Theme.of(context).colorScheme.secondaryContainer,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        _emailError!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .secondaryContainer,
                              fontWeight: FontWeight.w500,
                              fontSize: (Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.fontSize ??
                                      16) *
                                  ResponsiveUtils.responsiveFontScale(context),
                            ),
                      ),
                    ),
                  ),
                if (_emailError != null)
                  SizedBox(
                      height: ResponsiveUtils.responsiveSpacing(context, 16)),
                // Email input section
                Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal:
                          ResponsiveUtils.responsiveSpacing(context, 43)),
                  child: Form(
                    key: _formKey,
                    child: Container(
                      height: ResponsiveUtils.responsiveButtonHeight(context),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .primaryContainer
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(
                            ResponsiveUtils.responsiveBorderRadius(
                                context, 20)),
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
                                      context, 20)),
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
                                      fontSize: (Theme.of(context)
                                                  .textTheme
                                                  .headlineSmall
                                                  ?.fontSize ??
                                              26) *
                                          ResponsiveUtils.responsiveFontScale(
                                              context),
                                    ),
                                decoration: InputDecoration(
                                  hintText: 'email',
                                  hintStyle: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w500,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary
                                            .withValues(alpha: 0.7),
                                        fontSize: (Theme.of(context)
                                                    .textTheme
                                                    .headlineSmall
                                                    ?.fontSize ??
                                                26) *
                                            ResponsiveUtils.responsiveFontScale(
                                                context),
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
                                      context, 20)),
                              child: authState.isLoading
                                  ? SizedBox(
                                      width: ResponsiveUtils.responsiveIconSize(
                                          context, 20),
                                      height:
                                          ResponsiveUtils.responsiveIconSize(
                                              context, 20),
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          Theme.of(context)
                                              .colorScheme
                                              .secondaryContainer,
                                        ),
                                      ),
                                    )
                                  : Text(
                                      'lets go!',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w500,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .secondaryContainer,
                                            fontSize: (Theme.of(context)
                                                        .textTheme
                                                        .bodyLarge
                                                        ?.fontSize ??
                                                    20) *
                                                ResponsiveUtils
                                                    .responsiveFontScale(
                                                        context),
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
                    height: ResponsiveUtils.responsiveSpacing(context, 26.761)),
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
