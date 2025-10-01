import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../controllers/training_profile_controller.dart';
import 'training_profile_card.dart';

class TrainingProfileSelector extends ConsumerWidget {
  final Function(TrainingProfileEntity)? onEdit;
  final Function(TrainingProfileEntity)? onTap;
  final Function(TrainingProfileEntity)? onCopy;
  final Function(TrainingProfileEntity)? onDelete;
  final Function(int oldIndex, int newIndex)? onReorder;

  const TrainingProfileSelector({
    super.key,
    this.onEdit,
    this.onTap,
    this.onCopy,
    this.onDelete,
    this.onReorder,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(trainingProfileControllerProvider);
    final profiles = profileState.profiles;

    // If loading, show indicator
    if (profileState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // If no profiles, show empty state
    if (profiles.isEmpty) {
      return Center(
        child: Text(
          'No training programs yet',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
          ),
        ),
      );
    }

    // Sort profiles by created date (newest first) for now
    // TODO: Add order field later for drag-to-reorder
    final sortedProfiles = List<TrainingProfileEntity>.from(profiles)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    // Show all profiles as reorderable list if onReorder provided and multiple profiles
    if (onReorder != null && sortedProfiles.length > 1) {
      return ReorderableListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: sortedProfiles.length,
        onReorder: onReorder!,
        itemBuilder: (context, index) {
          final profile = sortedProfiles[index];
          return Padding(
            key: ValueKey(profile.id),
            padding: EdgeInsets.only(
              bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
            ),
            child: TrainingProfileCard(
              profile: profile,
              onTap: () => onTap?.call(profile),
              onEdit: onEdit != null ? () => onEdit!(profile) : null,
              onCopy: () => onCopy?.call(profile),
              onDelete: () => onDelete?.call(profile),
            ),
          );
        },
      );
    } else {
      // Regular column layout when no reordering needed or single profile
      return Column(
        children: sortedProfiles.map((profile) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
            ),
            child: TrainingProfileCard(
              profile: profile,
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
