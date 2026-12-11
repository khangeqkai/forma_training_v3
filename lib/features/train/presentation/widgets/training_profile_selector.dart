import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/reorderable_list_wrapper.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../controllers/training_profile_controller.dart';
import '../../../../core/widgets/insight_placeholder.dart';
import 'training_profile_card.dart';
import 'training_profile_placeholder.dart';
import 'workout_template_starter.dart';
import '../../domain/entities/training_template_entity.dart';
import '../train_strings.dart';

class TrainingProfileSelector extends ConsumerWidget {
  final Function(TrainingProfileEntity)? onEdit;
  final Function(TrainingProfileEntity)? onTap;
  final Function(TrainingProfileEntity)? onCopy;
  final Function(TrainingProfileEntity)? onDelete;
  final Function(int oldIndex, int newIndex)? onReorder;

  /// The workout whose Start is loading (its checks and the device start).
  final String? startingProfileId;

  /// Opens the editor, blank or from a template; offered when the list is
  /// empty.
  final void Function([TrainingTemplateEntity? template])? onNewWorkout;

  const TrainingProfileSelector({
    super.key,
    this.onEdit,
    this.onTap,
    this.onCopy,
    this.onDelete,
    this.onReorder,
    this.onNewWorkout,
    this.startingProfileId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(trainingProfileControllerProvider);

    // Loading, or not loaded yet: never "no workouts" before the first load
    final loading = profileState.isLoading || !profileState.hasLoaded;
    return ContentSwap(
      child: loading
          ? const TrainingProfilePlaceholder(key: ValueKey('loading'))
          : KeyedSubtree(
              key: const ValueKey('loaded'),
              child: _loaded(context, profileState),
            ),
    );
  }

  Widget _loaded(BuildContext context, TrainingProfileState profileState) {
    final profiles = profileState.profiles;
    final error = profileState.loadError;
    if (error != null) {
      return Center(
        child: Text(
          error,
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .bodyLarge
              ?.copyWith(color: Theme.of(context).colorScheme.error),
        ),
      );
    }

    final unreadable = profileState.unreadableCount;
    if (unreadable > 0) {
      return Column(
        children: [
          Text(
            TrainStrings.unreadableWorkouts(unreadable),
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Theme.of(context).colorScheme.error),
          ),
          const SizedBox(
              height: AppSpacing.md),
          if (profiles.isNotEmpty) _list(context, profiles),
        ],
      );
    }

    // If no profiles, show empty state
    if (profiles.isEmpty) {
      return WorkoutTemplateStarter(
        onPick: (template) => onNewWorkout?.call(template),
        onBuildYourOwn: () => onNewWorkout?.call(),
      );
    }

    return _list(context, profiles);
  }

  /// The workouts, in the order the controller gives (the user's own).
  Widget _list(BuildContext context, List<TrainingProfileEntity> sortedProfiles) {
    // Show all profiles as reorderable list if onReorder provided and multiple profiles
    if (onReorder != null && sortedProfiles.length > 1) {
      return ReorderableListWrapper<TrainingProfileEntity>(
        items: sortedProfiles,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        onReorder: onReorder!,
        itemBuilder: (context, profile, index) {
          return TrainingProfileCard(
            key: ValueKey(profile.id),
            profile: profile,
            isStarting: profile.id == startingProfileId,
            onTap: () => onTap?.call(profile),
            onEdit: onEdit != null ? () => onEdit!(profile) : null,
            onCopy: () => onCopy?.call(profile),
            onDelete: () => onDelete?.call(profile),
          );
        },
        itemPadding: (context, index) => const EdgeInsets.only(
          bottom: AppSpacing.lg,
        ),
      );
    } else {
      // Regular column layout when no reordering needed or single profile
      return Column(
        children: sortedProfiles.map((profile) {
          return Padding(
            padding: const EdgeInsets.only(
              bottom: AppSpacing.lg,
            ),
            child: TrainingProfileCard(
              profile: profile,
              isStarting: profile.id == startingProfileId,
              onTap: () => onTap?.call(profile),
              onEdit: onEdit != null ? () => onEdit!(profile) : null,
              onCopy: () => onCopy?.call(profile),
              onDelete: () => onDelete?.call(profile),
            ),
          );
        }).toList(),
      );
    }
  }
}
