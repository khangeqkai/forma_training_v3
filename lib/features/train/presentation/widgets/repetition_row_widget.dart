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
        left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
        right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
        top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
      ),
      padding: EdgeInsets.all(
          ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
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
      child: Row(
        children: [
          // Index number
          Container(
            width: ResponsiveUtils.responsiveIconSize(context, 28),
            height: ResponsiveUtils.responsiveIconSize(context, 28),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              '$index',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),

          SizedBox(
              width:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

          // Checkbox with larger tap area
          GestureDetector(
            onTap: onToggleSelection,
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: EdgeInsets.all(
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              child: Container(
                width: ResponsiveUtils.responsiveIconSize(context, 24),
                height: ResponsiveUtils.responsiveIconSize(context, 24),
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
                        size: ResponsiveUtils.responsiveIconSize(context, 16),
                      )
                    : null,
              ),
            ),
          ),

          SizedBox(
              width:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

          // Label with duration and load - Tappable to edit
          Expanded(
            child: GestureDetector(
              onTap: onEdit,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    RepetitionFormatService.getRepetitionSubtitle(
                        repetition, targetPowerMode),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  SizedBox(
                      height: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.xs)),
                  Text(
                    RepetitionFormatService.getRepetitionTypeString(
                        repetition.type),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.primary.withValues(alpha: 0.7),
                        ),
                  ),
                ],
              ),
            ),
          ),

          // Edit button
          IconButton(
            icon: Icon(
              Icons.edit,
              color: colorScheme.primary,
              size: ResponsiveUtils.responsiveIconSize(context, 18),
            ),
            onPressed: onEdit,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),

          SizedBox(
              width:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),

          // Delete button
          IconButton(
            icon: Icon(
              Icons.close,
              color: colorScheme.primary,
              size: ResponsiveUtils.responsiveIconSize(context, 20),
            ),
            onPressed: onDelete,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}
