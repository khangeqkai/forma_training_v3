import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/icon_sizes.dart';
import '../../../../core/theme/durations.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/auth_state.dart';
import '../controllers/auth_controller.dart';
import '../widgets/email_input_widget.dart';
import '../widgets/otp_input_widget.dart';

class AuthPage extends ConsumerWidget {
  const AuthPage({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    
    ref.listen(authControllerProvider, (previous, next) {
      // Only show error if it's new and different from previous
      if (next.error != null && 
          context.mounted && 
          (previous?.error != next.error)) {
        LoggerService.warning('AuthPage: Showing error to user - ${next.error}');
        
        // Clear any existing SnackBars first
        ScaffoldMessenger.of(context).clearSnackBars();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: AppDurations.notification,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            action: SnackBarAction(
              label: AppStrings.dismiss,
              textColor: Theme.of(context).colorScheme.onError,
              onPressed: () {
                if (context.mounted) {
                  ref.read(authControllerProvider.notifier).clearError();
                  ScaffoldMessenger.of(context).clearSnackBars();
                }
              },
            ),
          ),
        );
      }
    });
    
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && context.mounted) {
          if (authState.currentStep == AuthStep.otpVerification) {
            ref.read(authControllerProvider.notifier).resetToEmailInput();
          } else {
            // On email input step, do nothing - prevent app from minimizing
            LoggerService.info('AuthPage: Back button pressed on email input - ignoring to prevent app minimize');
          }
        }
      },
      child: authState.currentStep == AuthStep.otpVerification
          ? _buildOtpScreen(context, ref, authState)
          : _buildDefaultScreen(context, authState),
    );
  }
  
  Widget _buildOtpScreen(BuildContext context, WidgetRef ref, AuthState authState) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primaryContainer, // Auth gradient start (#282b32)
              Theme.of(context).colorScheme.secondary,        // Auth gradient end (#443e3b)
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: ResponsiveUtils.getMaxContentWidth(context),
              ),
              child: Padding(
                padding: ResponsiveUtils.responsivePadding(context),
                child: ResponsiveUtils.responsiveLayout(
                  context,
                  mobile: _buildMobileOtpLayout(context, ref, authState),
                  mobileLandscape: _buildLandscapeOtpLayout(context, ref, authState),
                  tablet: _buildTabletOtpLayout(context, ref, authState),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileOtpLayout(BuildContext context, WidgetRef ref, AuthState authState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
        Text(
          'Enter verification code',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
            fontSize: Theme.of(context).textTheme.headlineMedium!.fontSize! * 
                ResponsiveUtils.responsiveFontScale(context),
          ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const OtpInputWidget(),
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),
              ],
            ),
          ),
        ),
        _buildContinueButton(context, ref),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
      ],
    );
  }

  Widget _buildLandscapeOtpLayout(BuildContext context, WidgetRef ref, AuthState authState) {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Enter verification code',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: Theme.of(context).textTheme.headlineMedium!.fontSize! * 
                      ResponsiveUtils.responsiveFontScale(context),
                ),
              ),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
              const OtpInputWidget(),
            ],
          ),
        ),
        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
        Expanded(
          flex: 1,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildContinueButton(context, ref),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabletOtpLayout(BuildContext context, WidgetRef ref, AuthState authState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),
        Text(
          'Enter verification code',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
            fontSize: Theme.of(context).textTheme.headlineLarge!.fontSize! * 
                ResponsiveUtils.responsiveFontScale(context),
          ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xxl)),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const OtpInputWidget(),
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xxl)),
              ],
            ),
          ),
        ),
        _buildContinueButton(context, ref),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
      ],
    );
  }
  
  Widget _buildContinueButton(BuildContext context, WidgetRef ref) {
    final buttonHeight = ResponsiveUtils.responsiveButtonHeight(context);
    final iconSize = ResponsiveUtils.responsiveIconSize(context, 20);
    final circleSize = buttonHeight; // Make circles same height as button
    
    return Row(
      children: [
        // Left circular button
        _buildNavButton(
          onTap: () {
            ref.read(authControllerProvider.notifier).resetToEmailInput();
          },
          child: Container(
            width: circleSize,
            height: circleSize,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: SvgPicture.asset(
                'assets/Icons/Arrow_Back.svg',
                width: iconSize,
                height: iconSize,
                colorFilter: ColorFilter.mode(Theme.of(context).colorScheme.primary, BlendMode.srcIn),
              ),
            ),
          ),
        ),
        
        // Spacing between circular button and rectangle
        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        
        // Center rectangular continue button
        Expanded(
          child: GestureDetector(
            onTap: () => _handleContinue(context, ref),
            child: Container(
              height: buttonHeight,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(35),
              ),
              child: Center(
                child: Text(
                  'continue',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.50),
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
        
        // Spacing between rectangle and circular button
        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        
        // Right circular button
        _buildNavButton(
          onTap: () => _handleContinue(context, ref),
          child: Container(
            width: circleSize,
            height: circleSize,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: SvgPicture.asset(
                'assets/Icons/Arrow_Forward.svg',
                width: iconSize,
                height: iconSize,
                colorFilter: ColorFilter.mode(Theme.of(context).colorScheme.primary, BlendMode.srcIn),
              ),
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildNavButton({required VoidCallback onTap, required Widget child}) {
    return GestureDetector(
      onTap: onTap,
      child: child,
    );
  }
  
  Widget _buildDefaultScreen(BuildContext context, AuthState authState) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getTitle(authState.currentStep)),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: AppEdgeInsets.lg,
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _getIcon(authState.currentStep),
                  size: AppIconSizes.massive,
                  color: Theme.of(context).colorScheme.primary,
                ),
                AppSizedBox.heightXl,
                Text(
                  _getDescription(authState.currentStep),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                  ),
                  textAlign: TextAlign.center,
                ),
                AppSizedBox.heightXl,
                _buildCurrentStep(authState.currentStep),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  void _handleContinue(BuildContext context, WidgetRef ref) {
    // This method would need access to the OTP input widget's state
    // For now, we'll let the OTP input widget handle auto-verification
    // when all 6 digits are entered
    FocusScope.of(context).unfocus();
  }

  Widget _buildCurrentStep(AuthStep step) {
    // Removed excessive debug logging that was triggering every rebuild
    switch (step) {
      case AuthStep.emailInput:
        return const EmailInputWidget();
      case AuthStep.otpVerification:
        return const OtpInputWidget();
      case AuthStep.authenticated:
        return Builder(
          builder: (context) => Column(
            children: [
              Icon(
                Icons.check_circle,
                color: Theme.of(context).colorScheme.primary,
                size: AppIconSizes.huge,
              ),
              AppSizedBox.heightMd,
              Text(
                AppStrings.authenticationSuccessful,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
    }
  }
  
  String _getTitle(AuthStep step) {
    switch (step) {
      case AuthStep.emailInput:
        return AppStrings.signIn;
      case AuthStep.otpVerification:
        return AppStrings.verifyCode;
      case AuthStep.authenticated:
        return AppStrings.welcome;
    }
  }
  
  IconData _getIcon(AuthStep step) {
    switch (step) {
      case AuthStep.emailInput:
        return Icons.email_outlined;
      case AuthStep.otpVerification:
        return Icons.security_outlined;
      case AuthStep.authenticated:
        return Icons.check_circle_outlined;
    }
  }
  
  String _getDescription(AuthStep step) {
    switch (step) {
      case AuthStep.emailInput:
        return AppStrings.enterEmailToGetStarted;
      case AuthStep.otpVerification:
        return AppStrings.weSentYouCode;
      case AuthStep.authenticated:
        return AppStrings.youAreNowSignedIn;
    }
  }
}