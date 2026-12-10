import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/reorderable_list_wrapper.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../../home/presentation/widgets/device_pairing_dialog.dart';
import '../../../train/presentation/pages/training_session_page.dart';
import '../../../train/presentation/pages/training_page.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../controllers/training_profile_controller.dart';
import '../add_strings.dart';
import '../providers/training_profile_providers.dart';
import 'benchmarks_page.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/snackbar_service.dart';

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
                    width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
                    height: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
                    decoration: const BoxDecoration(
                      color: Colors.transparent,
                    ),
                    child: Icon(
                      Icons.add,
                      color: Theme.of(context).colorScheme.primary,
                      size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
                    ),
                  ),
                  // Small spacing between icon and title
                  SizedBox(
                      width: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.md)),
                  // Time to train title - give it more space
                  Expanded(
                    child: Text(
                      AppStrings.timeToTrain,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                  ),

                  SizedBox(
                      width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                  // Pair Device button
                  const PairDeviceButton(),
                ],
              ),

              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.chartBaseline)),

              // Training cards section with drag and drop
              Expanded(
                child: profilesAsync.when(
                  // Keep the list on screen while it reloads after a reorder
                  skipLoadingOnReload: true,
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, stack) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          AddStrings.loadError('$error'),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.error),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        FilledButton(
                          onPressed: () => ref.invalidate(trainingProfilesProvider),
                          child: const Text(AppStrings.retry),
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
            SnackBarService.showError(context, AddStrings.saveOrderFailed);
          }
        }
      },
      itemBuilder: (context, profile, index) {
        return _buildTrainingCardFromProfile(
          key: ValueKey(profile.id),
          context: context,
          ref: ref,
          profile: profile,
          index: index,
        );
      },
      itemPadding: (context, index) => EdgeInsets.only(
        bottom: index < profiles.length - 1
            ? ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)
            : BottomBarGeometry.of(context).contentClearance,
      ),
    );
  }

  Widget _buildTrainingCardFromProfile({
    Key? key,
    required BuildContext context,
    required WidgetRef ref,
    required TrainingProfileEntity profile,
    required int index,
  }) {
    return _buildTrainingCard(
      key: key,
      context: context,
      title: profile.title,
      description: profile.description,
      icon: profile.icon,
      onTap: () => _handleProfileAction(context, ref, profile),
      showDragHandle: true,
      dragIndex: index,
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
    int? dragIndex,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final primary = Theme.of(context).colorScheme.primary;
    return GlassCard(
      key: key,
      height: ResponsiveUtils.isSmallMobile(context)
          ? AppComponentHeights.trainingCardSmall
          : AppComponentHeights.trainingCardStandard,
      width: double.infinity,
      borderRadius:
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.lg),
      onTap: onTap,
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
            child: Icon(icon, color: primary, size: AppIconSizes.md),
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
                  style: textTheme.headlineSmall?.copyWith(color: primary),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  description,
                  style: textTheme.bodySmall?.copyWith(color: primary),
                ),
              ],
            ),
          ),

          // Info icon or drag handle
          SizedBox(
            width: ResponsiveUtils.responsiveIconSize(
                context, AppIconSizes.md),
            height: ResponsiveUtils.responsiveIconSize(
                context, AppIconSizes.md),
            child: showDragHandle
                ? ReorderableDragStartListener(
                    index: dragIndex!,
                    child: Icon(
                      Icons.drag_handle,
                      color: primary.withValues(alpha: AppOpacity.x60),
                      size: ResponsiveUtils.responsiveIconSize(
                          context, AppIconSizes.md),
                    ),
                  )
                : Icon(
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

  void _handleProfileAction(BuildContext context, WidgetRef ref, TrainingProfileEntity profile) {
    switch (profile.action) {
      case TrainingProfileAction.navigateToPlayground:
        _handleTrainingSelection(context, ref, 'playground');
        break;
      case TrainingProfileAction.navigateToBenchmarks:
        _navigateToBenchmarks(context);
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

  void _navigateToTraining(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const TrainingPage(),
      ),
    );
  }
}
