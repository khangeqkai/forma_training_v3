import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/services/repetition_format_service.dart';
import '../train_strings.dart';

/// One row of a set: a work rep (numbered) or a rest (a slim line).
///
/// Tapping edits the row; in select mode it ticks it instead, and the
/// delete button gives way to a checkbox.
class RepetitionRowWidget extends StatelessWidget {
  /// The work rep's number in its set; null for a rest.
  final int? index;
  final Repetition repetition;
  final bool isSelected;
  final bool selecting;
  final TargetPowerMode targetPowerMode;
  final VoidCallback onToggleSelection;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  /// Length of the rest line.
  static const double _restLineWidth = 16;

  const RepetitionRowWidget({
    super.key,
    required this.index,
    required this.repetition,
    required this.isSelected,
    required this.selecting,
    required this.targetPowerMode,
    required this.onToggleSelection,
    required this.onEdit,
    required this.onDelete,
  });

  bool get _isRest => repetition.type == RepetitionType.rest;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final spacingSm = ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm);

    return Padding(
      padding: EdgeInsets.only(
        left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        top: _isRest ? 0 : spacingSm,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: selecting ? onToggleSelection : onEdit,
          borderRadius: BorderRadius.circular(AppBorderRadius.sm),
          child: _isRest
              ? _buildRest(context, colorScheme)
              : _buildWork(context, colorScheme),
        ),
      ),
    );
  }

  Widget _buildRest(BuildContext context, ColorScheme colorScheme) {
    final textTheme = Theme.of(context).textTheme;
    final gap = ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm);
    return SizedBox(
      height: AppComponentHeights.buttonSmall,
      child: Row(
        children: [
          SizedBox(
            width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
            child: selecting
                ? Center(child: SelectBox(selected: isSelected))
                : null,
          ),
          SizedBox(width: gap),
          Container(
            width: _restLineWidth,
            height: AppBorderWidth.thick,
            color: AppColors.rest,
          ),
          SizedBox(width: gap),
          Expanded(
            child: Text(
              TrainStrings.restRow(repetition.durationSeconds),
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: AppOpacity.x70),
              ),
            ),
          ),
          if (!selecting) _deleteButton(context, colorScheme),
        ],
      ),
    );
  }

  Widget _buildWork(BuildContext context, ColorScheme colorScheme) {
    final textTheme = Theme.of(context).textTheme;
    final gap = ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm);
    final xs = ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs);
    final iconSize = ResponsiveUtils.responsiveIconSize(context, AppIconSizes.sm);
    final iconColor = colorScheme.primary.withValues(alpha: AppOpacity.x70);
    final valueStyle = textTheme.bodyMedium?.copyWith(color: colorScheme.primary);

    return Container(
      decoration: BoxDecoration(
        color: isSelected
            ? colorScheme.tertiary.withValues(alpha: AppOpacity.x20)
            : colorScheme.primary.withValues(alpha: AppOpacity.x10),
        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
        border: Border.all(
          color: isSelected ? colorScheme.tertiary : Colors.transparent,
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: AppOpacity.x20),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppBorderRadius.sm),
                  bottomLeft: Radius.circular(AppBorderRadius.sm),
                ),
              ),
              child: Text(
                '${index ?? ''}',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: gap, vertical: gap),
                child: Row(
                  children: [
                    if (selecting) ...[
                      SelectBox(selected: isSelected),
                      SizedBox(width: gap),
                    ],
                    Text(
                      RepetitionFormatService.getRepetitionTypeString(
                          repetition.type),
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: gap),
                    Icon(Icons.timer, color: iconColor, size: iconSize),
                    SizedBox(width: xs),
                    Text(TrainStrings.seconds(repetition.durationSeconds),
                        style: valueStyle),
                    if (repetition.targetLoad != null) ...[
                      SizedBox(width: gap),
                      Icon(Icons.bolt, color: iconColor, size: iconSize),
                      SizedBox(width: xs),
                      Text(
                        targetPowerMode == TargetPowerMode.manual
                            ? '${repetition.targetLoad}kg'
                            : '${repetition.targetLoad}%',
                        style: valueStyle,
                      ),
                    ],
                    const Spacer(),
                    if (!selecting) _deleteButton(context, colorScheme),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _deleteButton(BuildContext context, ColorScheme colorScheme) {
    return IconButton(
      icon: Icon(
        Icons.close,
        color: colorScheme.primary,
        size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
      ),
      onPressed: onDelete,
      padding: EdgeInsets.all(
          ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
      constraints: const BoxConstraints(),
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
