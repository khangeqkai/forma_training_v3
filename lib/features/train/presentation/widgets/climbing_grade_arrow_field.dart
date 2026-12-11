import 'package:flutter/material.dart';
import '../../../../core/widgets/form_field_surface.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/tap_target.dart';

class ClimbingGradeArrowField extends StatelessWidget {
  final String hint;
  final String? scale;
  final String? grade;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const ClimbingGradeArrowField({
    super.key,
    required this.hint,
    this.scale,
    this.grade,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasValue = scale != null && grade != null;

    return FormFieldSurface(
      child: Row(
        children: [
          // Left arrow (decrease)
          TapTarget(
            onTap: onDecrease,
            child: Container(
              width: AppIconSizes.lg, // Match weight field exactly
              height: AppIconSizes.lg, // Match weight field exactly
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: AppOpacity.x10),
                borderRadius: BorderRadius.circular(AppBorderRadius.sm),
              ),
              child: Icon(
                Icons.keyboard_arrow_left,
                color: colorScheme.primary,
                size: AppIconSizes.md, // Match weight field exactly
              ),
            ),
          ),
          // Grade display with label
          Expanded(
            child: Center(
              child: hasValue 
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${hint.split(' ')[0]}:$grade', // "Bouldering:V4" or "Sport:16"
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        scale!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.primary.withValues(alpha: AppOpacity.x60),
                          fontWeight: FontWeight.w400,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  )
                : Text(
                    hint,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: colorScheme.primary.withValues(alpha: AppOpacity.x60),
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.center,
                  ),
            ),
          ),
          // Right arrow (increase)
          TapTarget(
            onTap: onIncrease,
            child: Container(
              width: AppIconSizes.lg, // Match weight field exactly
              height: AppIconSizes.lg, // Match weight field exactly
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: AppOpacity.x10),
                borderRadius: BorderRadius.circular(AppBorderRadius.sm),
              ),
              child: Icon(
                Icons.keyboard_arrow_right,
                color: colorScheme.primary,
                size: AppIconSizes.md, // Match weight field exactly
              ),
            ),
          ),
        ],
      ),
    );
  }
}