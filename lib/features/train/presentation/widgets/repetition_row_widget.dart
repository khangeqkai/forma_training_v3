import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/data_rows.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/services/repetition_format_service.dart';
import '../train_strings.dart';

/// One row of a set: a work rep (number, hand, hold time, target) or a
/// rest (a labelled divider).
///
/// Tapping edits the row; in select mode it ticks it instead. Rows are
/// deleted in select mode.
class RepetitionRowWidget extends StatelessWidget {
  /// The work rep's number in its set; null for a rest.
  final int? index;
  final Repetition repetition;
  final bool isSelected;
  final bool selecting;
  final TargetPowerMode targetPowerMode;
  final VoidCallback onToggleSelection;
  final VoidCallback onEdit;

  const RepetitionRowWidget({
    super.key,
    required this.index,
    required this.repetition,
    required this.isSelected,
    required this.selecting,
    required this.targetPowerMode,
    required this.onToggleSelection,
    required this.onEdit,
  });

  bool get _isRest => repetition.type == RepetitionType.rest;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: isSelected
          ? colorScheme.tertiary.withValues(alpha: AppOpacity.x20)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(AppBorderRadius.sm),
      child: InkWell(
        onTap: selecting ? onToggleSelection : onEdit,
        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
        child: _isRest
            ? _buildRest(context)
            : _buildWork(context, colorScheme),
      ),
    );
  }

  Widget _buildRest(BuildContext context) {
    final divider =
        LabelledDivider(TrainStrings.restInSet(repetition.durationSeconds));
    if (!selecting) return divider;
    return Row(
      children: [
        SelectBox(selected: isSelected),
        Expanded(child: divider),
      ],
    );
  }

  Widget _buildWork(BuildContext context, ColorScheme colorScheme) {
    final textTheme = Theme.of(context).textTheme;
    final gap = ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm);
    final dim = colorScheme.primary.withValues(alpha: AppOpacity.x50);
    final target = repetition.targetLoad;

    return SizedBox(
      height: AppComponentHeights.buttonMedium,
      child: Row(
        children: [
          if (selecting) ...[
            SelectBox(selected: isSelected),
            SizedBox(width: gap),
          ],
          SizedBox(
            width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
            child: Text(
              '${index ?? ''}',
              style: textTheme.bodyMedium?.copyWith(color: dim),
            ),
          ),
          SizedBox(width: gap),
          Text(
            RepetitionFormatService.getRepetitionTypeString(repetition.type),
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(width: gap),
          Text(
            TrainStrings.seconds(repetition.durationSeconds),
            style: textTheme.bodyMedium?.copyWith(color: dim),
          ),
          const Spacer(),
          if (target != null)
            Text(
              RepetitionFormatService.formatTarget(target, targetPowerMode),
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}

/// The select-mode checkbox: gold when ticked.
class SelectBox extends StatelessWidget {
  const SelectBox({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final size = ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: selected ? colorScheme.tertiary : Colors.transparent,
        borderRadius: BorderRadius.circular(AppBorderRadius.xs),
        border: Border.all(
          color: selected ? colorScheme.tertiary : colorScheme.primary,
          width: AppBorderWidth.thick,
        ),
      ),
      child: selected
          ? Icon(
              Icons.check,
              size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.sm),
              color: colorScheme.onTertiary,
            )
          : null,
    );
  }
}
