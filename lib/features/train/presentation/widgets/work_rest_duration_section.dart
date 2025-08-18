import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';

class WorkRestDurationSection extends StatelessWidget {
  final int workDurationSeconds;
  final int restDurationSeconds;
  final Function(int) onWorkDurationChanged;
  final Function(int) onRestDurationChanged;

  const WorkRestDurationSection({
    super.key,
    required this.workDurationSeconds,
    required this.restDurationSeconds,
    required this.onWorkDurationChanged,
    required this.onRestDurationChanged,
  });

  void _updateWorkDuration(int delta) {
    final newDuration = (workDurationSeconds + delta).clamp(5, 300); // 5s to 5min
    onWorkDurationChanged(newDuration);
  }

  void _updateRestDuration(int delta) {
    final newDuration = (restDurationSeconds + delta).clamp(5, 300); // 5s to 5min
    onRestDurationChanged(newDuration);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Interval Timing',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 18 * ResponsiveUtils.responsiveFontScale(context),
                fontWeight: FontWeight.w600,
              ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.medium),
            ),
          ),
          padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
          ),
          child: Row(
            children: [
              // Work Duration
              Expanded(
                child: _buildDurationColumn(
                  context,
                  'Work',
                  workDurationSeconds,
                  () => _updateWorkDuration(-5), // Decrease by 5s
                  () => _updateWorkDuration(5),  // Increase by 5s
                ),
              ),
              
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
              
              // Rest Duration
              Expanded(
                child: _buildDurationColumn(
                  context,
                  'Rest',
                  restDurationSeconds,
                  () => _updateRestDuration(-5), // Decrease by 5s
                  () => _updateRestDuration(5),  // Increase by 5s
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDurationColumn(
    BuildContext context,
    String label,
    int seconds,
    VoidCallback onDecrease,
    VoidCallback onIncrease,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Align(
          alignment: Alignment.topLeft,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                  fontSize: 16 * ResponsiveUtils.responsiveFontScale(context),
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        
        // Duration counter
        _buildDurationCounter(context, seconds, onDecrease, onIncrease),
      ],
    );
  }

  Widget _buildDurationCounter(
    BuildContext context,
    int seconds,
    VoidCallback onDecrease,
    VoidCallback onIncrease,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Decrease button
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              FocusScope.of(context).unfocus();
              onDecrease();
            },
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
            ),
            child: Container(
              padding: EdgeInsets.all(
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
              ),
              child: Transform.rotate(
                angle: -1.5708, // -90 degrees to point left
                child: Icon(
                  Icons.change_history,
                  color: Theme.of(context).colorScheme.primary,
                  size: ResponsiveUtils.responsiveIconSize(context, 18),
                ),
              ),
            ),
          ),
        ),
        
        // Duration display
        SizedBox(
          width: ResponsiveUtils.responsiveSpacing(context, 80),
          child: Center(
            child: Column(
              children: [
                Text(
                  seconds.toString(),
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 64 * ResponsiveUtils.responsiveFontScale(context),
                        fontWeight: FontWeight.w500,
                        height: 1.0,
                        fontFamily: 'Poppins',
                      ),
                ),
                Text(
                  'seconds',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                        fontSize: 12 * ResponsiveUtils.responsiveFontScale(context),
                      ),
                ),
              ],
            ),
          ),
        ),
        
        // Increase button
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              FocusScope.of(context).unfocus();
              onIncrease();
            },
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
            ),
            child: Container(
              padding: EdgeInsets.all(
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
              ),
              child: Transform.rotate(
                angle: 1.5708, // 90 degrees to point right
                child: Icon(
                  Icons.change_history,
                  color: Theme.of(context).colorScheme.primary,
                  size: ResponsiveUtils.responsiveIconSize(context, 18),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}