import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/consistent_back_button.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../../home/presentation/widgets/device_pairing_dialog.dart';
import '../../../train/presentation/pages/training_session_page.dart';

class TrainingsPage extends ConsumerWidget {
  const TrainingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent)),

                  // Header section
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Trainings icon
                      Container(
                        width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
                        height: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
                        decoration: const BoxDecoration(
                          color: Colors.transparent,
                        ),
                        child: Icon(
                          Icons.fitness_center,
                          color: Theme.of(context).colorScheme.primary,
                          size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.large),
                        ),
                      ),
                      // Small spacing between icon and title
                      SizedBox(
                          width: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.smMd)),
                      // Trainings title - give it more space
                      Expanded(
                        child: Text(
                          AppStrings.trainings,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontSize: Theme.of(context).textTheme.headlineSmall!.fontSize! *
                                    ResponsiveUtils.responsiveFontScale(context),
                                height: 1.0,
                              ),
                        ),
                      ),

                      SizedBox(
                          width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.smMd)),
                      // Pair Device button
                      const PairDeviceButton(),
                    ],
                  ),

                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.chartBaseline)),

                  // Training cards section
                  Expanded(
                    child: Column(
                      children: [
                        // Power card (coming soon)
                        _buildTrainingCard(
                          context: context,
                          ref: ref,
                          title: AppStrings.power,
                          description: AppStrings.powerDescription,
                          icon: Icons.flash_on,
                          onTap: () => _handlePowerSelection(context, ref),
                          isComingSoon: true,
                        ),

                        SizedBox(
                            height: ResponsiveUtils.responsiveSpacing(
                                context, AppSpacing.md)),

                        // Endurance card (coming soon)
                        _buildTrainingCard(
                          context: context,
                          ref: ref,
                          title: AppStrings.endurance,
                          description: AppStrings.enduranceDescription,
                          icon: Icons.timer,
                          onTap: () => _handleEnduranceSelection(context, ref),
                          isComingSoon: true,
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
            StandardizedBackButton(
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrainingCard({
    required BuildContext context,
    required WidgetRef ref,
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
    bool isComingSoon = false,
  }) {
    return SizedBox(
      height: ResponsiveUtils.isSmallMobile(context) ? AppComponentHeights.trainingCardSmall : AppComponentHeights.trainingCardStandard,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
            ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: isComingSoon ? 0.05 : 0.1),
              borderRadius: BorderRadius.circular(
                  ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
              border: Border.all(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: isComingSoon ? 0.05 : 0.1),
                width: 0.5,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: isComingSoon ? null : onTap,
                borderRadius: BorderRadius.circular(
                    ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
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
                          color: Theme.of(context).colorScheme.primary.withValues(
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
                                        fontSize:
                                            (ResponsiveUtils.isSmallMobile(context)
                                                    ? 22
                                                    : 25) *
                                                ResponsiveUtils.responsiveFontScale(
                                                    context),
                                        color: Theme.of(context).colorScheme.primary.withValues(
                                          alpha: isComingSoon ? 0.3 : 1.0,
                                        ),
                                        height: 1.0,
                                      ),
                                ),
                                if (isComingSoon) ...[
                                  SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                                      vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                                    ),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(
                                        ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                                      ),
                                    ),
                                    child: Text(
                                      AppStrings.comingSoon,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            fontSize: 10 * ResponsiveUtils.responsiveFontScale(context),
                                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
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
                                    color: Theme.of(context).colorScheme.primary.withValues(
                                      alpha: isComingSoon ? 0.3 : 1.0,
                                    ),
                                    height: 1.2,
                                  ),
                            ),
                          ],
                        ),
                      ),

                      // Info icon (only for non-coming-soon items)
                      if (!isComingSoon)
                        SizedBox(
                          width: ResponsiveUtils.responsiveIconSize(context, 24),
                          height: ResponsiveUtils.responsiveIconSize(context, 24),
                          child: Icon(
                            Icons.info_outline,
                            color: Theme.of(context).colorScheme.primary,
                            size: ResponsiveUtils.responsiveIconSize(context, 20),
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

  void _handlePowerSelection(BuildContext context, WidgetRef ref) {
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
          builder: (context) => const TrainingSessionPage(trainingType: 'power'),
        ),
      );
    }
  }

  void _handleEnduranceSelection(BuildContext context, WidgetRef ref) {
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
          builder: (context) => const TrainingSessionPage(trainingType: 'endurance'),
        ),
      );
    }
  }
}