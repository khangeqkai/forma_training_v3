import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';

class SetsAndWorkDurationSection extends StatelessWidget {
  final int sets;
  final int workDurationSeconds;
  final Function(int) onSetsChanged;
  final Function(int) onWorkDurationChanged;

  const SetsAndWorkDurationSection({
    super.key,
    required this.sets,
    required this.workDurationSeconds,
    required this.onSetsChanged,
    required this.onWorkDurationChanged,
  });

  void _updateSets(int delta) {
    final newSets = (sets + delta).clamp(1, 99);
    if (newSets != sets) {
      onSetsChanged(newSets);
    }
  }

  void _updateWorkDuration(int delta) {
    final newWorkDuration = (workDurationSeconds + delta).clamp(1, 300);
    if (newWorkDuration != workDurationSeconds) {
      onWorkDurationChanged(newWorkDuration);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sets & Hold Duration',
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
          child: Row(
            children: [
              // Sets section (left)
              Expanded(
                child: _buildCounterSection(
                  context,
                  label: 'Sets',
                  value: sets,
                  onDecrement: () => _updateSets(-1),
                  onIncrement: () => _updateSets(1),
                ),
              ),
              // Work Duration in seconds section (right)
              Expanded(
                child: _buildCounterSection(
                  context,
                  label: 'Hold Duration',
                  value: workDurationSeconds,
                  onDecrement: () => _updateWorkDuration(-1),
                  onIncrement: () => _updateWorkDuration(1),
                ),
              ),
            ],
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
      crossAxisAlignment: CrossAxisAlignment.start,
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
            // Fixed width container for number to handle 300 with responsive scaling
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