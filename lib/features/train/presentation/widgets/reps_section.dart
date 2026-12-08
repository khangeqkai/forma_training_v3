import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';

class RepsSection extends StatelessWidget {
  final int reps;
  final Function(int) onRepsChanged;

  const RepsSection({
    super.key,
    required this.reps,
    required this.onRepsChanged,
  });

  void _updateReps(int delta) {
    final newReps = (reps + delta).clamp(1, 99);
    if (newReps != reps) {
      onRepsChanged(newReps);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Reps',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontSize: GridTypography.size18 * ResponsiveUtils.responsiveFontScale(context),
                height: GridTypography.height18,
                fontWeight: FontWeight.w600,
              ),
        ),
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        Container(
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(
                  context, AppBorderRadius.medium),
            ),
          ),
          padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
          ),
          child: Center(
            child: _buildCounterSection(
              context,
              label: 'Reps',
              value: reps,
              onDecrement: () => _updateReps(-1),
              onIncrement: () => _updateReps(1),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCounterSection(
    BuildContext context, {
    required String label,
    required int value,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontSize: GridTypography.size16 * ResponsiveUtils.responsiveFontScale(context),
                height: GridTypography.height16,
                fontWeight: FontWeight.w400,
              ),
        ),
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Decrease button
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  FocusScope.of(context).unfocus();
                  onDecrement();
                },
                borderRadius: BorderRadius.circular(
                  ResponsiveUtils.responsiveBorderRadius(
                      context, AppBorderRadius.small),
                ),
                child: Container(
                  padding: EdgeInsets.all(
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                  ),
                  child: Transform.rotate(
                    angle: -1.5708, // -90 degrees to point left
                    child: Icon(
                      Icons.change_history,
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.5),
                      size: ResponsiveUtils.responsiveIconSize(context, 20),
                    ),
                  ),
                ),
              ),
            ),
            // Fixed width container for number to handle 99 with responsive scaling
            SizedBox(
              width: ResponsiveUtils.responsiveSpacing(context, 80),
              child: Center(
                child: Text(
                  value.toString(),
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize:
                            GridTypography.size60 * ResponsiveUtils.responsiveFontScale(context),
                        fontWeight: FontWeight.w500,
                        height: 1.0,
                      ),
                ),
              ),
            ),
            // Increase button
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  FocusScope.of(context).unfocus();
                  onIncrement();
                },
                borderRadius: BorderRadius.circular(
                  ResponsiveUtils.responsiveBorderRadius(
                      context, AppBorderRadius.small),
                ),
                child: Container(
                  padding: EdgeInsets.all(
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                  ),
                  child: Transform.rotate(
                    angle: 1.5708, // 90 degrees to point right
                    child: Icon(
                      Icons.change_history,
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.5),
                      size: ResponsiveUtils.responsiveIconSize(context, 20),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}