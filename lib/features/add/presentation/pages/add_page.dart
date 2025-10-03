import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/reorderable_list_wrapper.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../../home/presentation/widgets/device_pairing_dialog.dart';
import '../../../train/presentation/pages/training_session_page.dart';
import '../../../train/presentation/pages/endurance_profile_page.dart';
import '../../../train/presentation/pages/training_page.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../controllers/training_profile_controller.dart';
import '../providers/training_profile_providers.dart';
import 'benchmarks_page.dart';

class AddPage extends ConsumerWidget {
  const AddPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profilesAsync = ref.watch(trainingProfilesProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false, // Let MainNavigationPage handle bottom padding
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
                  // Back/Add icon
                  Container(
                    width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
                    height: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
                    decoration: const BoxDecoration(
                      color: Colors.transparent,
                    ),
                    child: Icon(
                      Icons.add,
                      color: Theme.of(context).colorScheme.primary,
                      size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.large),
                    ),
                  ),
                  // Small spacing between icon and title
                  SizedBox(
                      width: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.smMd)),
                  // Time to train title - give it more space
                  Expanded(
                    child: Text(
                      AppStrings.timeToTrain,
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

              // Training cards section with drag and drop
              Expanded(
                child: profilesAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, stack) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Error: $error',
                          style: TextStyle(color: Theme.of(context).colorScheme.error),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ElevatedButton(
                          onPressed: () => ref.invalidate(trainingProfilesProvider),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                  data: (profiles) => _buildReorderableTrainingCards(context, ref, profiles),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReorderableTrainingCards(BuildContext context, WidgetRef ref, List<TrainingProfileEntity> profiles) {
    return ReorderableListWrapper<TrainingProfileEntity>(
      items: profiles,
      onReorder: (oldIndex, newIndex) async {
        // Handle the reordering
        final success = await ref
            .read(trainingProfileControllerProvider.notifier)
            .reorderProfiles(profiles, oldIndex, newIndex);

        if (success) {
          // Invalidate the async provider to refresh the data
          ref.invalidate(trainingProfilesProvider);
        } else {
          // Show error message if reordering failed
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Failed to save profile order'),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        }
      },
      itemBuilder: (context, profile, index) {
        return _buildTrainingCardFromProfile(
          key: ValueKey(profile.id),
          context: context,
          ref: ref,
          profile: profile,
        );
      },
      itemPadding: (context, index) => EdgeInsets.only(
        bottom: index < profiles.length - 1
            ? ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)
            : AppSpacing.floatingNavSpacing, // Extra space for floating navigation bar
      ),
    );
  }

  Widget _buildTrainingCardFromProfile({
    Key? key,
    required BuildContext context,
    required WidgetRef ref,
    required TrainingProfileEntity profile,
  }) {
    return _buildTrainingCard(
      key: key,
      context: context,
      title: profile.title,
      description: profile.description,
      icon: profile.icon,
      onTap: () => _handleProfileAction(context, ref, profile),
      showDragHandle: true,
    );
  }

  Widget _buildTrainingCard({
    Key? key,
    required BuildContext context,
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
    bool showDragHandle = false,
  }) {
    return SizedBox(
      key: key,
      height: ResponsiveUtils.isSmallMobile(context) ? AppComponentHeights.trainingCardSmall : AppComponentHeights.trainingCardStandard,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
            ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(
                  ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
              border: Border.all(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                width: 0.5,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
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
                          color: Theme.of(context).colorScheme.primary,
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
                                    color: Theme.of(context).colorScheme.primary,
                                    height: 1.0,
                                  ),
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
                                    color: Theme.of(context).colorScheme.primary,
                                    height: 1.2,
                                  ),
                            ),
                          ],
                        ),
                      ),

                      // Info icon or drag handle
                      SizedBox(
                        width: ResponsiveUtils.responsiveIconSize(context, 24),
                        height: ResponsiveUtils.responsiveIconSize(context, 24),
                        child: showDragHandle
                            ? ReorderableDragStartListener(
                                index: 0, // This will be handled by the ReorderableListView
                                child: Icon(
                                  Icons.drag_handle,
                                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                                  size: ResponsiveUtils.responsiveIconSize(context, 20),
                                ),
                              )
                            : Icon(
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

  void _handleProfileAction(BuildContext context, WidgetRef ref, TrainingProfileEntity profile) {
    switch (profile.action) {
      case TrainingProfileAction.navigateToPlayground:
        _handleTrainingSelection(context, ref, 'playground');
        break;
      case TrainingProfileAction.navigateToBenchmarks:
        _navigateToBenchmarks(context);
        break;
      case TrainingProfileAction.navigateToEnduranceTraining:
        _navigateToEnduranceTraining(context);
        break;
      case TrainingProfileAction.navigateToTraining:
        _navigateToTraining(context);
        break;
    }
  }

  void _handleTrainingSelection(
      BuildContext context, WidgetRef ref, String trainingType) {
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
          builder: (context) => TrainingSessionPage(trainingType: trainingType),
        ),
      );
    }
  }

  void _navigateToBenchmarks(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const BenchmarksPage(),
      ),
    );
  }

  void _navigateToEnduranceTraining(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const EnduranceProfilePage(),
      ),
    );
  }

  void _navigateToTraining(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const TrainingPage(),
      ),
    );
  }
}
