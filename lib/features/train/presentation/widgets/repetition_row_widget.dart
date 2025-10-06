import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/services/repetition_format_service.dart';

class RepetitionRowWidget extends StatelessWidget {
  final int index;
  final Repetition repetition;
  final bool isSelected;
  final TargetPowerMode targetPowerMode;
  final VoidCallback onToggleSelection;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const RepetitionRowWidget({
    super.key,
    required this.index,
    required this.repetition,
    required this.isSelected,
    required this.targetPowerMode,
    required this.onToggleSelection,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: EdgeInsets.only(
        left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
      ),
      decoration: BoxDecoration(
        color: isSelected
            ? colorScheme.primary.withValues(alpha: 0.3)
            : colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: isSelected
            ? Border.all(
                color: colorScheme.primary,
                width: 2,
              )
            : null,
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Index number - full height rectangle
            Container(
              width: ResponsiveUtils.responsiveIconSize(context, 32),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.2),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  bottomLeft: Radius.circular(8),
                ),
              ),
              child: Text(
                '$index',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),

          // Content area with padding
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
              ),
              child: Row(
                children: [
                  // Checkbox with larger tap area
                  GestureDetector(
                    onTap: onToggleSelection,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                        vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                      ),
                      child: Container(
                        width: ResponsiveUtils.responsiveIconSize(context, 20),
                        height: ResponsiveUtils.responsiveIconSize(context, 20),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? colorScheme.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: colorScheme.primary,
                            width: 2,
                          ),
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check,
                                color: colorScheme.onPrimary,
                                size: ResponsiveUtils.responsiveIconSize(context, 14),
                              )
                            : null,
                      ),
                    ),
                  ),

                  SizedBox(
                      width:
                          ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),

                  // Label with duration and load in single line - Tappable to edit
                  Expanded(
                    child: GestureDetector(
                      onTap: onEdit,
                      child: Row(
                        children: [
                          // Hand type (Left/Right/Rest)
                          Text(
                            RepetitionFormatService.getRepetitionTypeString(
                                repetition.type),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          SizedBox(
                              width: ResponsiveUtils.responsiveSpacing(
                                  context, AppSpacing.sm)),

                          // Duration with timer icon
                          Icon(
                            Icons.timer,
                            color: colorScheme.primary.withValues(alpha: 0.7),
                            size: ResponsiveUtils.responsiveIconSize(context, 16),
                          ),
                          SizedBox(
                              width: ResponsiveUtils.responsiveSpacing(
                                  context, AppSpacing.xs)),
                          Text(
                            '${repetition.durationSeconds}s',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.primary,
                                ),
                          ),

                          // Load with power icon (only for work reps)
                          if (repetition.targetLoad != null) ...[
                            SizedBox(
                                width: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.sm)),
                            Icon(
                              Icons.bolt,
                              color: colorScheme.primary.withValues(alpha: 0.7),
                              size: ResponsiveUtils.responsiveIconSize(context, 16),
                            ),
                            SizedBox(
                                width: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.xs)),
                            Text(
                              targetPowerMode == TargetPowerMode.manual
                                  ? '${repetition.targetLoad}kg'
                                  : '${repetition.targetLoad}%',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.primary,
                                  ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  // Delete button only
                  IconButton(
                    icon: Icon(
                      Icons.close,
                      color: colorScheme.primary,
                      size: ResponsiveUtils.responsiveIconSize(context, 18),
                    ),
                    onPressed: onDelete,
                    padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, 4)),
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          ),
          ],
        ),
      ),
    );
  }
}
