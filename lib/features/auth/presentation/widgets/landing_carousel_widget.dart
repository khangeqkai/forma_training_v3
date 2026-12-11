import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/form_validators.dart';
import '../../../../core/widgets/form_field_surface.dart';
import '../../domain/services/otp_processing_service.dart';
import '../controllers/auth_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../auth_strings.dart';

/// The sign-in landing: the mountain photo, the tagline and the email field
/// with its "Send code" button.
class LandingCarouselWidget extends ConsumerStatefulWidget {
  const LandingCarouselWidget({super.key});

  @override
  ConsumerState<LandingCarouselWidget> createState() =>
      _LandingCarouselWidgetState();
}

class _LandingCarouselWidgetState extends ConsumerState<LandingCarouselWidget> {
  // Layout from the landing design, on the 8px grid.
  static const double _logoWidth = 184;
  static const double _logoHeight = 32;
  static const double _taglineWidth = 344;
  static const double _formGap = 72;
  static const double _formInset = 40;
  final _emailController = TextEditingController();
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
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: Column(
              children: [
                SizedBox(
                    height: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.xxl)),
                // Forma Logo
                Container(
                  width: ResponsiveUtils.responsiveSpacing(context, _logoWidth),
                  height:
                      ResponsiveUtils.responsiveSpacing(context, _logoHeight),
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/forma_banner.png'),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width:
                      ResponsiveUtils.responsiveSpacing(context, _taglineWidth),
                  child: Text(
                    AuthStrings.tagline,
                    textAlign: TextAlign.center,
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
                SizedBox(
                    height:
                        ResponsiveUtils.responsiveSpacing(context, _formGap)),
                Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveUtils.responsiveSpacing(
                          context, _formInset)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FormFieldSurface(
                        overImage: true,
                        child: TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.email],
                          onSubmitted: (_) => _handleSendOtp(),
                          maxLines: 1,
                          style: textTheme.bodyLarge
                              ?.copyWith(color: colorScheme.primary),
                          decoration: InputDecoration(
                            hintText: AuthStrings.email,
                            hintStyle: textTheme.bodyLarge?.copyWith(
                                color: colorScheme.primary
                                    .withValues(alpha: AppOpacity.x60)),
                          ),
                          enabled: !authState.isLoading,
                          onChanged: (value) {
                            if (mounted && _emailError != null) {
                              setState(() => _emailError = null);
                            }
                          },
                        ),
                      ),
                      if (_emailError != null) ...[
                        AppSizedBox.heightSm,
                        Padding(
                          padding: AppEdgeInsets.horizontalSm,
                          child: Text(
                            _emailError!,
                            style: textTheme.bodySmall
                                ?.copyWith(color: colorScheme.error),
                          ),
                        ),
                      ],
                      AppSizedBox.heightMd,
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed:
                              authState.isLoading ? null : _handleSendOtp,
                          child: authState.isLoading
                              ? SizedBox.square(
                                  dimension: AppIconSizes.md,
                                  child: CircularProgressIndicator(
                                    strokeWidth: AppBorderWidth.thick,
                                    color: colorScheme.onPrimary,
                                  ),
                                )
                              : const Text(AuthStrings.sendCode),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                    height:
                        ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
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
              AppColors.backgroundTop.withValues(alpha: AppOpacity.x70),
              AppColors.backgroundTop,
            ],
            stops: const [0.0, 0.657, 0.816, 1.0],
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
      // A timeout is reported by the controller's own error message.
    });
  }
}
