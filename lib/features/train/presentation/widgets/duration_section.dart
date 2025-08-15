import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';

class DurationSection extends StatelessWidget {
  final String title;
  final int minutes;
  final int seconds;
  final Function(int) onMinutesChanged;
  final Function(int) onSecondsChanged;

  const DurationSection({
    super.key,
    required this.title,
    required this.minutes,
    required this.seconds,
    required this.onMinutesChanged,
    required this.onSecondsChanged,
  });

  void _updateMinutes(int delta) {
    final newMinutes = (minutes + delta).clamp(0, 59);
    if (newMinutes != minutes) {
      onMinutesChanged(newMinutes);
    }
  }

  void _updateSeconds(int delta) {
    final newSeconds = (seconds + delta).clamp(0, 59);
    if (newSeconds != seconds) {
      onSecondsChanged(newSeconds);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 18 * ResponsiveUtils.responsiveFontScale(context),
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
              // Minutes section (left)
              Expanded(
                child: _buildTimeCounterSection(
                  context,
                  label: 'Minutes',
                  value: minutes,
                  onDecrement: () => _updateMinutes(-1),
                  onIncrement: () => _updateMinutes(1),
                ),
              ),
              // Seconds section (right)
              Expanded(
                child: _buildTimeCounterSection(
                  context,
                  label: 'Seconds',
                  value: seconds,
                  onDecrement: () => _updateSeconds(-1),
                  onIncrement: () => _updateSeconds(1),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimeCounterSection(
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
                fontSize: 16 * ResponsiveUtils.responsiveFontScale(context),
                fontWeight: FontWeight.w400,
              ),
        ),
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Left button (decrease)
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
            // Fixed width container for number to handle 59 with responsive scaling
            SizedBox(
              width: ResponsiveUtils.responsiveSpacing(context, 80),
              child: Center(
                child: Text(
                  value.toString(),
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize:
                            60 * ResponsiveUtils.responsiveFontScale(context),
                        fontWeight: FontWeight.w500,
                        height: 1.0,
                      ),
                ),
              ),
            ),
            // Right button (increase)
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