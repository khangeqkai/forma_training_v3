import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/utils/form_validators.dart';
import '../../domain/services/otp_processing_service.dart';
import '../controllers/auth_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../auth_strings.dart';
import '../../../../core/widgets/glass_card.dart';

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
  static const double _emailFieldWidth = 344;
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _pageController = PageController();
  bool _isDisposed = false;
  int _currentPage = 0;
  Timer? _autoScrollTimer;
  String? _emailError;

  @override
  void initState() {
    super.initState();
    _startAutoScroll();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _autoScrollTimer?.cancel();
    _emailController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoScroll() {
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!_isDisposed && mounted) {
        final nextPage = (_currentPage + 1) % 2;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _onPageChanged(int page) {
    if (mounted) {
      setState(() {
        _currentPage = page;
      });
    }
  }

  String _getPageText() {
    switch (_currentPage) {
      case 0:
        return 'Track your training.\nAnywhere, anytime.';
      case 1:
        return 'Track your progress with friends';
      default:
        return 'Track your training.\nAnywhere, anytime.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      body: Stack(
        children: [
          // PageView for carousel
          PageView(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            children: [
              _buildPage1(),
              _buildPage3(),
            ],
          ),

          // Fixed UI elements
          SafeArea(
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
                // Animated Progress indicators
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(2, (index) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: EdgeInsets.only(
                            right: index < 1
                                ? ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)
                                : 0),
                        width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xxl),
                        height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? AppColors.accent
                              : AppColors.disabled,
                          borderRadius: BorderRadius.circular(AppBorderRadius.full),
                        ),
                      );
                    }),
                  ),
                ),
                SizedBox(
                    height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                // Dynamic text based on current page
                SizedBox(
                  width: ResponsiveUtils.responsiveSpacing(context, _taglineWidth),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Text(
                      _getPageText(),
                      key: ValueKey(_currentPage),
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.primary,
                          ),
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
                        color: AppColors.accent
                            .withValues(alpha: AppOpacity.x10),
                        borderRadius: BorderRadius.circular(
                            ResponsiveUtils.responsiveBorderRadius(
                                context, AppBorderRadius.sm)),
                        border: Border.all(
                          color:
                              AppColors.accent,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        _emailError!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.accent,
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
                    child: GlassCard(
                      style: GlassCardStyle.tinted,
                      borderRadius: AppBorderRadius.lg,
                      height: ResponsiveUtils.responsiveButtonHeight(context),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                                ResponsiveUtils.responsiveBorderRadius(
                                    context, AppBorderRadius.lg)),
                            border: GradientBoxBorder(
                              gradient: LinearGradient(
                                colors: [
                                  Theme.of(context).colorScheme.primary,
                                  AppColors.accent,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              // Email input
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.only(left: AppSpacing.md),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: IntrinsicWidth(
                                      child: SizedBox(
                                        width:
                                            ResponsiveUtils.responsiveSpacing(
                                                context, _emailFieldWidth),
                                        child: TextFormField(
                                          controller: _emailController,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          textInputAction: TextInputAction.done,
                                          onFieldSubmitted: (_) =>
                                              _handleSendOtp(),
                                          maxLines: 1,
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w500,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .primary,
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
                                            isDense: true,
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
                                  ),
                                ),
                              ),
                              // Let's go button
                              GestureDetector(
                                onTap:
                                    authState.isLoading ? null : _handleSendOtp,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal:
                                          ResponsiveUtils.responsiveSpacing(
                                              context, AppSpacing.sm)),
                                  child: authState.isLoading
                                      ? SizedBox(
                                          width: ResponsiveUtils
                                              .responsiveIconSize(context, AppIconSizes.md),
                                          height: ResponsiveUtils
                                              .responsiveIconSize(context, AppIconSizes.md),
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
                                              .labelLarge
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
                ),
                SizedBox(
                    height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage1() {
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
              AppColors.backgroundTop
                  .withValues(alpha: AppOpacity.x70),
              AppColors.backgroundTop,
            ],
            stops: const [0.0, 0.657, 0.816, 1.0],
          ),
        ),
      ),
    );
  }


  Widget _buildPage3() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.backgroundTop, // Purple-blue equivalent
            AppColors.backgroundBottom, // Purple equivalent
            AppColors.accent, // Pink equivalent
            AppColors.backgroundTop, // Dark at bottom
          ],
          stops: [0.0, 0.3, 0.7, 1.0],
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
              Theme.of(context).colorScheme.scrim.withValues(alpha: AppOpacity.x30),
            ],
            stops: const [0.0, 0.6, 1.0],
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
