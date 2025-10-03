import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../../home/presentation/widgets/device_pairing_dialog.dart';
import '../../../train/presentation/pages/training_session_page.dart';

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
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primaryContainer, // Auth gradient start
              Theme.of(context).colorScheme.secondary, // Auth gradient end
            ],
          ),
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
                                context, AppIconSizes.extraLarge),
                            height: ResponsiveUtils.responsiveIconSize(
                                context, AppIconSizes.extraLarge),
                            decoration: const BoxDecoration(
                              color: Colors.transparent,
                            ),
                            child: Icon(
                              Icons.speed,
                              color: Theme.of(context).colorScheme.primary,
                              size: ResponsiveUtils.responsiveIconSize(
                                  context, AppIconSizes.large),
                            ),
                          ),
                          // Small spacing between icon and title
                          SizedBox(
                              width: ResponsiveUtils.responsiveSpacing(
                                  context, AppSpacing.smMd)),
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
                                    fontSize: Theme.of(context)
                                            .textTheme
                                            .headlineSmall!
                                            .fontSize! *
                                        ResponsiveUtils.responsiveFontScale(
                                            context),
                                    height: 1.0,
                                  ),
                            ),
                          ),

                          SizedBox(
                              width: ResponsiveUtils.responsiveSpacing(
                                  context, AppSpacing.smMd)),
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
                                                      AppBorderRadius.card)),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary
                                                  .withValues(
                                                      alpha: 0.4 *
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

                            SizedBox(
                                height: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.md)),

                            // Sustainable Force card
                            _buildBenchmarkCard(
                              context: context,
                              ref: ref,
                              title: AppStrings.sustainableForce,
                              description: AppStrings.sustainableForceDescription,
                              icon: Icons.trending_up,
                              onTap: () =>
                                  _handleSustainableForceSelection(context, ref),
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
    return SizedBox(
      height: ResponsiveUtils.isSmallMobile(context)
          ? AppComponentHeights.trainingCardSmall
          : AppComponentHeights.trainingCardStandard,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
            ResponsiveUtils.responsiveBorderRadius(
                context, AppBorderRadius.card)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme
                  .primary
                  .withValues(alpha: isComingSoon ? 0.05 : 0.1),
              borderRadius: BorderRadius.circular(
                  ResponsiveUtils.responsiveBorderRadius(
                      context, AppBorderRadius.card)),
              border: Border.all(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: isComingSoon ? 0.05 : 0.1),
                width: 0.5,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: isComingSoon ? null : onTap,
                borderRadius: BorderRadius.circular(
                    ResponsiveUtils.responsiveBorderRadius(
                        context, AppBorderRadius.card)),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.isMobile(context)
                        ? AppSpacing.lg
                        : AppSpacing.xl,
                    vertical: ResponsiveUtils.isMobile(context)
                        ? AppSpacing.md
                        : AppSpacing.lg,
                  ),
                  child: Row(
                    children: [
                      // Icon
                      SizedBox(
                        width: ResponsiveUtils.isSmallMobile(context) ? 28 : 32,
                        height:
                            ResponsiveUtils.isSmallMobile(context) ? 28 : 32,
                        child: Icon(
                          icon,
                          color:
                              Theme.of(context).colorScheme.primary.withValues(
                                    alpha: isComingSoon ? 0.3 : 1.0,
                                  ),
                          size:
                              ResponsiveUtils.isSmallMobile(context) ? 20 : 24,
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
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontSize: (ResponsiveUtils
                                                    .isSmallMobile(context)
                                                ? 22
                                                : 25) *
                                            ResponsiveUtils.responsiveFontScale(
                                                context),
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary
                                            .withValues(
                                              alpha: isComingSoon ? 0.3 : 1.0,
                                            ),
                                        height: 1.0,
                                      ),
                                ),
                                if (isComingSoon) ...[
                                  SizedBox(
                                      width: ResponsiveUtils.responsiveSpacing(
                                          context, AppSpacing.sm)),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal:
                                          ResponsiveUtils.responsiveSpacing(
                                              context, AppSpacing.sm),
                                      vertical:
                                          ResponsiveUtils.responsiveSpacing(
                                              context, AppSpacing.xs),
                                    ),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(
                                        ResponsiveUtils.responsiveBorderRadius(
                                            context, AppBorderRadius.small),
                                      ),
                                    ),
                                    child: Text(
                                      AppStrings.comingSoon,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            fontSize: 10 *
                                                ResponsiveUtils
                                                    .responsiveFontScale(
                                                        context),
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary
                                                .withValues(alpha: 0.5),
                                            height: 1.0,
                                          ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              description,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    fontSize:
                                        (ResponsiveUtils.isSmallMobile(context)
                                                ? 11
                                                : 12) *
                                            ResponsiveUtils.responsiveFontScale(
                                                context),
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary
                                        .withValues(
                                          alpha: isComingSoon ? 0.3 : 1.0,
                                        ),
                                    height: 1.2,
                                  ),
                            ),
                          ],
                        ),
                      ),

                      // Info icon
                      if (!isComingSoon)
                        SizedBox(
                          width:
                              ResponsiveUtils.responsiveIconSize(context, 24),
                          height:
                              ResponsiveUtils.responsiveIconSize(context, 24),
                          child: Icon(
                            Icons.info_outline,
                            color: Theme.of(context).colorScheme.primary,
                            size:
                                ResponsiveUtils.responsiveIconSize(context, 20),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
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

  void _handleSustainableForceSelection(BuildContext context, WidgetRef ref) {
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
              const TrainingSessionPage(trainingType: 'sustainable_force'),
        ),
      );
    }
  }

}
