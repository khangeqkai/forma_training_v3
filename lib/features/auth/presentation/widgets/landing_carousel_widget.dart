import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/utils/form_validators.dart';
import '../../domain/services/otp_processing_service.dart';
import '../controllers/auth_controller.dart';
import '../../../../core/theme/durations.dart';
import '../../../../core/theme/responsive_helpers.dart';

class LandingCarouselWidget extends ConsumerStatefulWidget {
  const LandingCarouselWidget({super.key});

  @override
  ConsumerState<LandingCarouselWidget> createState() =>
      _LandingCarouselWidgetState();
}

class _LandingCarouselWidgetState extends ConsumerState<LandingCarouselWidget> {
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
        final nextPage = (_currentPage + 1) % 3;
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
        return 'Climb smarter, with data.';
      case 2:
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
              _buildPage2(),
              _buildPage3(),
            ],
          ),

          // Fixed UI elements
          SafeArea(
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
                // Animated Progress indicators
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(3, (index) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: EdgeInsets.only(
                            right: index < 2
                                ? ResponsiveUtils.responsiveSpacing(context, 14)
                                : 0),
                        width: ResponsiveUtils.responsiveSpacing(context, 50),
                        height: ResponsiveUtils.responsiveSpacing(context, 10),
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? Theme.of(context).colorScheme.secondaryContainer
                              : Theme.of(context).colorScheme.tertiaryContainer,
                          borderRadius: BorderRadius.circular(40),
                        ),
                      );
                    }),
                  ),
                ),
                SizedBox(
                    height: ResponsiveUtils.responsiveSpacing(context, 27)),
                // Dynamic text based on current page
                SizedBox(
                  width: ResponsiveUtils.responsiveSpacing(context, 343),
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
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 7.5, sigmaY: 7.5),
                        child: Container(
                          height:
                              ResponsiveUtils.responsiveButtonHeight(context),
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primaryContainer
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(
                                ResponsiveUtils.responsiveBorderRadius(
                                    context, 20)),
                            border: GradientBoxBorder(
                              gradient: LinearGradient(
                                colors: [
                                  Theme.of(context).colorScheme.primary,
                                  Theme.of(context)
                                      .colorScheme
                                      .secondaryContainer,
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
                                  padding: const EdgeInsets.only(left: 20),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: IntrinsicWidth(
                                      child: SizedBox(
                                        width:
                                            ResponsiveUtils.responsiveSpacing(
                                                context, 340),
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
                                                fontSize: (Theme.of(context)
                                                            .textTheme
                                                            .headlineSmall
                                                            ?.fontSize ??
                                                        26) *
                                                    ResponsiveUtils
                                                        .responsiveFontScale(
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
                                                      ResponsiveUtils
                                                          .responsiveFontScale(
                                                              context),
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
                                              context, 12)),
                                  child: authState.isLoading
                                      ? SizedBox(
                                          width: ResponsiveUtils
                                              .responsiveIconSize(context, 18),
                                          height: ResponsiveUtils
                                              .responsiveIconSize(context, 18),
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
                                              .labelLarge
                                              ?.copyWith(
                                                fontWeight: FontWeight.w500,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .secondaryContainer,
                                                fontSize: (Theme.of(context)
                                                            .textTheme
                                                            .labelLarge
                                                            ?.fontSize ??
                                                        16) *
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
                  ),
                ),
                SizedBox(
                    height: ResponsiveUtils.responsiveSpacing(context, 26.761)),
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
              Theme.of(context)
                  .colorScheme
                  .primaryContainer
                  .withValues(alpha: 0.655),
              Theme.of(context).colorScheme.primaryContainer,
            ],
            stops: const [0.0, 0.657, 0.816, 1.0],
          ),
        ),
      ),
    );
  }

  Widget _buildPage2() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/analytics_background.png'),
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
              Theme.of(context).colorScheme.primaryContainer,
            ],
            stops: const [0.726, 1.0],
          ),
        ),
      ),
    );
  }

  Widget _buildPage3() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context)
                .colorScheme
                .primaryContainer, // Purple-blue equivalent
            Theme.of(context).colorScheme.secondary, // Purple equivalent
            Theme.of(context).colorScheme.secondaryContainer, // Pink equivalent
            Theme.of(context).colorScheme.primaryContainer, // Dark at bottom
          ],
          stops: const [0.0, 0.3, 0.7, 1.0],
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
              Theme.of(context).colorScheme.scrim.withValues(alpha: 0.3),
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
