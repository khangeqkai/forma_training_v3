import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../controllers/endurance_profile_controller.dart';
import 'endurance_profile_card.dart';

class EnduranceProfileSelector extends ConsumerWidget {
  final VoidCallback? onEdit;
  final Function(EnduranceProfileEntity)? onTap;
  final Function(EnduranceProfileEntity)? onDelete;

  const EnduranceProfileSelector({
    super.key,
    this.onEdit,
    this.onTap,
    this.onDelete,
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
        onEdit: onEdit,
        onDelete: null, // Default profile cannot be deleted
      );
    }

    // Show all profiles as scrollable list of cards
    return Column(
      children: profiles.map((profile) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
          ),
          child: EnduranceProfileCard(
            profile: profile,
            onTap: () => onTap?.call(profile),
            onEdit: onEdit,
            onDelete: profile.isDefault ? null : () => onDelete?.call(profile),
          ),
        );
      }).toList(),
    );
  }
}