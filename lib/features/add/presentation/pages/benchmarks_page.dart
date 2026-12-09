import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../../home/presentation/widgets/device_pairing_dialog.dart';
import '../../../train/presentation/pages/training_session_page.dart';
import '../../../../core/constants/app_strings.dart';

class BenchmarksPage extends ConsumerStatefulWidget {
  final bool highlightMaxPull;

  const BenchmarksPage({super.key, this.highlightMaxPull = false});

  @override
  ConsumerState<BenchmarksPage> createState() => _BenchmarksPageState();
}

class _BenchmarksPageState extends ConsumerState<BenchmarksPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();

    // Create glow animation controller
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    // Start glow animation if highlight flag is true
    if (widget.highlightMaxPull) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _startGlowAnimation();
      });
    }
  }

  void _startGlowAnimation() async {
    // Glow 3 times
    for (int i = 0; i < 3; i++) {
      await _glowController.forward();
      await _glowController.reverse();
      if (i < 2) {
        await Future.delayed(const Duration(milliseconds: 100));
      }
    }
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: Stack(
          children: [
            SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.pageContent),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                          height: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.pageContent)),

                      // Header section
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Benchmarks icon
                          Container(
                            width: ResponsiveUtils.responsiveIconSize(
                                context, AppIconSizes.lg),
                            height: ResponsiveUtils.responsiveIconSize(
                                context, AppIconSizes.lg),
                            decoration: const BoxDecoration(
                              color: Colors.transparent,
                            ),
                            child: Icon(
                              Icons.speed,
                              color: Theme.of(context).colorScheme.primary,
                              size: ResponsiveUtils.responsiveIconSize(
                                  context, AppIconSizes.md),
                            ),
                          ),
                          // Small spacing between icon and title
                          SizedBox(
                              width: ResponsiveUtils.responsiveSpacing(
                                  context, AppSpacing.md)),
                          // Benchmarks title - give it more space
                          Expanded(
                            child: Text(
                              AppStrings.benchmarks,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                  ),
                            ),
                          ),

                          SizedBox(
                              width: ResponsiveUtils.responsiveSpacing(
                                  context, AppSpacing.md)),
                          // Pair Device button
                          const PairDeviceButton(),
                        ],
                      ),

                      SizedBox(
                          height: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.chartBaseline)),

                      // Benchmark cards section
                      Expanded(
                        child: Column(
                          children: [
                            // Max pull card with optional glow animation
                            AnimatedBuilder(
                              animation: _glowAnimation,
                              builder: (context, child) {
                                return Container(
                                  decoration: widget.highlightMaxPull
                                      ? BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                              ResponsiveUtils
                                                  .responsiveBorderRadius(
                                                      context,
                                                      AppBorderRadius.lg)),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary
                                                  .withValues(
                                                      alpha: AppOpacity.x40 *
                                                          _glowAnimation.value),
                                              blurRadius:
                                                  20 * _glowAnimation.value,
                                              spreadRadius:
                                                  4 * _glowAnimation.value,
                                            ),
                                          ],
                                        )
                                      : null,
                                  child: child,
                                );
                              },
                              child: _buildBenchmarkCard(
                                context: context,
                                ref: ref,
                                title: AppStrings.maxPull,
                                description: AppStrings.maxPullDescription,
                                icon: Icons.timeline,
                                onTap: () =>
                                    _handleMaxPullSelection(context, ref),
                              ),
                            ),

                            const Spacer(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            // Standardized back button
            UnifiedBottomBar.backOnly(
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBenchmarkCard({
    required BuildContext context,
    required WidgetRef ref,
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
    bool isComingSoon = false,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final primary = Theme.of(context).colorScheme.primary;
    final contentAlpha = isComingSoon ? AppOpacity.x30 : 1.0;
    return GlassCard(
      height: ResponsiveUtils.isSmallMobile(context)
          ? AppComponentHeights.trainingCardSmall
          : AppComponentHeights.trainingCardStandard,
      width: double.infinity,
      borderRadius:
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.lg),
      onTap: isComingSoon ? null : onTap,
      padding: EdgeInsets.symmetric(
        horizontal:
            ResponsiveUtils.isMobile(context) ? AppSpacing.lg : AppSpacing.xl,
        vertical:
            ResponsiveUtils.isMobile(context) ? AppSpacing.md : AppSpacing.lg,
      ),
      child: Row(
        children: [
          // Icon
          SizedBox(
            width: AppIconSizes.lg,
            height: AppIconSizes.lg,
            child: Icon(
              icon,
              color: primary.withValues(alpha: contentAlpha),
              size: AppIconSizes.md,
            ),
          ),

          SizedBox(
              width: ResponsiveUtils.isMobile(context)
                  ? AppSpacing.md
                  : AppSpacing.lg),

          // Text content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: textTheme.headlineSmall?.copyWith(
                        color: primary.withValues(alpha: contentAlpha),
                      ),
                    ),
                    if (isComingSoon) ...[
                      SizedBox(
                          width: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.sm)),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.sm),
                          vertical: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.xs),
                        ),
                        decoration: BoxDecoration(
                          color: primary.withValues(alpha: AppOpacity.x10),
                          borderRadius: BorderRadius.circular(
                            ResponsiveUtils.responsiveBorderRadius(
                                context, AppBorderRadius.sm),
                          ),
                        ),
                        child: Text(
                          AppStrings.comingSoon,
                          style: textTheme.labelSmall?.copyWith(
                            color: primary.withValues(alpha: AppOpacity.x50),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  description,
                  style: textTheme.bodySmall?.copyWith(
                    color: primary.withValues(alpha: contentAlpha),
                  ),
                ),
              ],
            ),
          ),

          // Info icon
          if (!isComingSoon)
            SizedBox(
              width:
                  ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
              height:
                  ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
              child: Icon(
                Icons.info_outline,
                color: primary,
                size: ResponsiveUtils.responsiveIconSize(
                    context, AppIconSizes.md),
              ),
            ),
        ],
      ),
    );
  }

  void _handleMaxPullSelection(BuildContext context, WidgetRef ref) {
    final deviceState = ref.read(deviceControllerProvider);
    final isConnected = deviceState.connectedDevices.isNotEmpty;

    if (!isConnected) {
      // Show device pairing dialog if not connected
      showDialog(
        context: context,
        builder: (BuildContext context) => const DevicePairingDialog(),
      );
    } else {
      // Navigate to training session if connected
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              const TrainingSessionPage(trainingType: 'max_pull'),
        ),
      );
    }
  }

}
