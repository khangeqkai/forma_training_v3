import 'package:flutter/material.dart';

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

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18), // Match weight field exactly
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          // Left arrow (decrease)
          GestureDetector(
            onTap: onDecrease,
            child: Container(
              width: 32, // Match weight field exactly
              height: 32, // Match weight field exactly
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.keyboard_arrow_left,
                color: colorScheme.primary,
                size: 20, // Match weight field exactly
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
                          fontSize: 16, // Match weight field exactly
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        scale!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.primary.withValues(alpha: 0.6),
                          fontSize: 12, // Fixed size for scale text
                          fontWeight: FontWeight.normal,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  )
                : Text(
                    hint,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: colorScheme.primary.withValues(alpha: 0.6),
                      fontSize: 16, // Match weight field exactly
                      fontWeight: FontWeight.normal,
                    ),
                    textAlign: TextAlign.center,
                  ),
            ),
          ),
          // Right arrow (increase)
          GestureDetector(
            onTap: onIncrease,
            child: Container(
              width: 32, // Match weight field exactly
              height: 32, // Match weight field exactly
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.keyboard_arrow_right,
                color: colorScheme.primary,
                size: 20, // Match weight field exactly
              ),
            ),
          ),
        ],
      ),
    );
  }
}