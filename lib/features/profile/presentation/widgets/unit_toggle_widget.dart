import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../controllers/profile_controller.dart';
import '../profile_strings.dart';

/// Compact kg | lbs switch for the Units row. The selected unit is gold, like
/// every active state; tapping the other one saves it through the profile
/// controller.
class UnitToggleWidget extends ConsumerWidget {
  const UnitToggleWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMetric = ref.watch(
        profileControllerProvider.select((state) => state.isMetricUnits));

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _unitChip(context, ref,
            label: AppStrings.kg, selected: isMetric),
        const SizedBox(width: AppSpacing.sm),
        _unitChip(context, ref,
            label: AppStrings.lbs, selected: !isMetric),
      ],
    );
  }

  Widget _unitChip(
    BuildContext context,
    WidgetRef ref, {
    required String label,
    required bool selected,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: selected ? null : (_) => _select(context, ref),
    );
  }

  Future<void> _select(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(profileControllerProvider.notifier).toggleUnits();
    } catch (error) {
      if (context.mounted) {
        SnackBarService.showError(
            context, ProfileStrings.couldNotChangeUnits(error));
      }
    }
  }
}
