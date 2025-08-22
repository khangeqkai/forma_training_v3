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
    // Calculate total seconds first to ensure minimum of 0
    final totalSeconds = (minutes * 60) + seconds;
    final newTotalSeconds = (totalSeconds + (delta * 60)).clamp(0, 3599); // 0s to 59min 59s
    final newMinutes = newTotalSeconds ~/ 60;
    final newSeconds = newTotalSeconds % 60;
    
    if (newMinutes != minutes) {
      onMinutesChanged(newMinutes);
    }
    if (newSeconds != seconds) {
      onSecondsChanged(newSeconds);
    }
  }

  void _updateSeconds(int delta) {
    // Calculate total seconds and ensure minimum of 0
    final totalSeconds = (minutes * 60) + seconds;
    final newTotalSeconds = (totalSeconds + delta).clamp(0, 3599); // 0s to 59min 59s
    final newMinutes = newTotalSeconds ~/ 60;
    final newSeconds = newTotalSeconds % 60;
    
    if (newMinutes != minutes) {
      onMinutesChanged(newMinutes);
    }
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
            color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.1),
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
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                  ),
                  child: Transform.rotate(
                    angle: -1.5708, // -90 degrees to point left
                    child: Icon(
                      Icons.change_history,
                      color: Theme.of(context).colorScheme.primary,
                      size: ResponsiveUtils.responsiveIconSize(context, 22),
                    ),
                  ),
                ),
              ),
            ),
            // Flexible container for number to handle 59 with responsive scaling
            Expanded(
              child: Center(
                child: Column(
                  children: [
                    Text(
                      value.toString(),
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontSize: 40 * ResponsiveUtils.responsiveFontScale(context),
                            fontWeight: FontWeight.w500,
                            height: 1.0,
                            fontFamily: 'Poppins',
                          ),
                    ),
                    Text(
                      label.toLowerCase(),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                            fontSize: 10 * ResponsiveUtils.responsiveFontScale(context),
                          ),
                    ),
                  ],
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
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                  ),
                  child: Transform.rotate(
                    angle: 1.5708, // 90 degrees to point right
                    child: Icon(
                      Icons.change_history,
                      color: Theme.of(context).colorScheme.primary,
                      size: ResponsiveUtils.responsiveIconSize(context, 22),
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