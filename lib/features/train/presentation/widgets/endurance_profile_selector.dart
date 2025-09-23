import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../controllers/endurance_profile_controller.dart';
import 'endurance_profile_card.dart';

class EnduranceProfileSelector extends ConsumerWidget {
  final Function(EnduranceProfileEntity)? onEdit;
  final Function(EnduranceProfileEntity)? onTap;
  final Function(EnduranceProfileEntity)? onCopy;
  final Function(EnduranceProfileEntity)? onDelete;
  final Function(int oldIndex, int newIndex)? onReorder;

  const EnduranceProfileSelector({
    super.key,
    this.onEdit,
    this.onTap,
    this.onCopy,
    this.onDelete,
    this.onReorder,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(enduranceProfileControllerProvider);
    final profiles = profileState.profiles;

    // If loading, show indicator
    if (profileState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // If no profiles loaded, show default
    if (profiles.isEmpty) {
      return EnduranceProfileCard(
        profile: EnduranceProfileEntity.defaultProfile,
        onTap: () => onTap?.call(EnduranceProfileEntity.defaultProfile),
        onEdit: onEdit != null ? () => onEdit!(EnduranceProfileEntity.defaultProfile) : null,
        onCopy: () => onCopy?.call(EnduranceProfileEntity.defaultProfile),
        onDelete: null, // Default profile cannot be deleted
      );
    }

    // Sort profiles by order for display
    final sortedProfiles = List<EnduranceProfileEntity>.from(profiles)
      ..sort((a, b) => a.order.compareTo(b.order));

    // Show all profiles as reorderable list if onReorder provided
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
            child: EnduranceProfileCard(
              profile: profile,
              onTap: () => onTap?.call(profile),
              onEdit: onEdit != null ? () => onEdit!(profile) : null,
              onCopy: () => onCopy?.call(profile),
              onDelete: profile.isDefault ? null : () => onDelete?.call(profile),
            ),
          );
        },
      );
    } else {
      // Regular column layout when no reordering needed
      return Column(
        children: sortedProfiles.map((profile) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
            ),
            child: EnduranceProfileCard(
              profile: profile,
              onTap: () => onTap?.call(profile),
              onEdit: onEdit != null ? () => onEdit!(profile) : null,
              onCopy: () => onCopy?.call(profile),
              onDelete: profile.isDefault ? null : () => onDelete?.call(profile),
            ),
          );
        }).toList(),
      );
    }
  }
}