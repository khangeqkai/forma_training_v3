import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../domain/entities/training_session_entity.dart';

class VoltageMonitoringWidget extends StatelessWidget {
  final TrainingModeState trainingState;

  const VoltageMonitoringWidget({
    super.key,
    required this.trainingState,
  });

  @override
  Widget build(BuildContext context) {
    final leftVoltage = trainingState.currentLeftVoltage;
    final rightVoltage = trainingState.currentRightVoltage;
    final isHallTriggered = trainingState.hallTriggered;
    final hallSensorState = trainingState.currentHallSensorState;

    return ClipRRect(
      borderRadius: BorderRadius.circular(ResponsiveUtils.responsiveBorderRadius(context, 20)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.glassOverlay,
            borderRadius: BorderRadius.circular(ResponsiveUtils.responsiveBorderRadius(context, 20)),
          ),
          child: Padding(
            padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Icon(
                      Icons.sensors,
                      color: Theme.of(context).colorScheme.secondary,
                      size: ResponsiveUtils.responsiveIconSize(context, 24),
                    ),
                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 8)),
                    Text(
                      'Hall Sensors',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: Theme.of(context).textTheme.titleMedium!.fontSize! * 
                                 ResponsiveUtils.responsiveFontScale(context),
                      ),
                    ),
                    const Spacer(),
                    // Hall sensor state indicator
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: ResponsiveUtils.responsiveSpacing(context, 8), 
                        vertical: ResponsiveUtils.responsiveSpacing(context, 4)
                      ),
                      decoration: BoxDecoration(
                        color: isHallTriggered
                            ? Theme.of(context).colorScheme.primaryContainer
                            : Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(ResponsiveUtils.responsiveBorderRadius(context, 4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: ResponsiveUtils.responsiveSpacing(context, 8),
                            height: ResponsiveUtils.responsiveSpacing(context, 8),
                            decoration: BoxDecoration(
                              color: isHallTriggered
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 4)),
                          Text(
                            isHallTriggered ? 'ACTIVE' : 'IDLE',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: isHallTriggered
                                  ? Theme.of(context).colorScheme.onPrimaryContainer
                                  : Theme.of(context).colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.bold,
                              fontSize: Theme.of(context).textTheme.labelSmall!.fontSize! * 
                                       ResponsiveUtils.responsiveFontScale(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

                // Responsive voltage readings display
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isCompact = constraints.maxWidth < 400;
                    final spacing = isCompact ? AppSpacing.sm : AppSpacing.md;
                    
                    if (isCompact) {
                      // Compact vertical layout for small screens
                      return Column(
                        children: [
                          // Device indicator
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: ResponsiveUtils.responsiveSpacing(context, 8),
                              vertical: ResponsiveUtils.responsiveSpacing(context, 4)
                            ),
                            decoration: BoxDecoration(
                              color: isHallTriggered
                                  ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.2)
                                  : Theme.of(context).colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(ResponsiveUtils.responsiveBorderRadius(context, 6)),
                              border: isHallTriggered 
                                  ? Border.all(color: Theme.of(context).colorScheme.primary, width: 1)
                                  : null,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.developer_board, 
                                     size: ResponsiveUtils.responsiveIconSize(context, 16),
                                     color: Theme.of(context).colorScheme.onSurfaceVariant),
                                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 4)),
                                Text('FormaDue L↔R',
                                     style: Theme.of(context).textTheme.labelSmall),
                                if (isHallTriggered) ...[
                                  SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 4)),
                                  Container(
                                    width: ResponsiveUtils.responsiveSpacing(context, 6),
                                    height: ResponsiveUtils.responsiveSpacing(context, 6),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).colorScheme.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, spacing)),
                          // Voltage readings in row
                          Row(
                            children: [
                              Expanded(
                                child: _buildVoltageReading(
                                  context,
                                  'Left Sensor',
                                  leftVoltage,
                                  Icons.chevron_left,
                                  isTriggered: isHallTriggered,
                                  hallSensorState: hallSensorState,
                                ),
                              ),
                              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, spacing)),
                              Expanded(
                                child: _buildVoltageReading(
                                  context,
                                  'Right Sensor',
                                  rightVoltage,
                                  Icons.chevron_right,
                                  isTriggered: isHallTriggered,
                                  hallSensorState: hallSensorState,
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    } else {
                      // Standard horizontal layout for larger screens
                      return Row(
                        children: [
                          // Left voltage
                          Expanded(
                            child: _buildVoltageReading(
                              context,
                              'Left Sensor',
                              leftVoltage,
                              Icons.chevron_left,
                              isTriggered: isHallTriggered,
                              hallSensorState: hallSensorState,
                            ),
                          ),
                          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, spacing)),
                          
                          // Device representation with alternating indicator
                          Container(
                            width: ResponsiveUtils.responsiveSpacing(context, 50),
                            height: ResponsiveUtils.responsiveSpacing(context, 60),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(ResponsiveUtils.responsiveBorderRadius(context, 8)),
                              border: Border.all(
                                color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.developer_board,
                                  size: ResponsiveUtils.responsiveIconSize(context, 20),
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 2)),
                                Text(
                                  'Forma',
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    fontSize: (Theme.of(context).textTheme.labelSmall!.fontSize! * 0.85) * 
                                             ResponsiveUtils.responsiveFontScale(context),
                                  ),
                                ),
                                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 1)),
                                // Channel indicator with hall state
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: ResponsiveUtils.responsiveSpacing(context, 3),
                                    vertical: ResponsiveUtils.responsiveSpacing(context, 1)
                                  ),
                                  decoration: BoxDecoration(
                                    color: isHallTriggered
                                        ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.4)
                                        : Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(ResponsiveUtils.responsiveBorderRadius(context, 2)),
                                    border: isHallTriggered 
                                        ? Border.all(color: Theme.of(context).colorScheme.primary, width: 1)
                                        : null,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'L↔R',
                                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                          color: Theme.of(context).colorScheme.primary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: (Theme.of(context).textTheme.labelSmall!.fontSize! * 0.7) * 
                                                   ResponsiveUtils.responsiveFontScale(context),
                                        ),
                                      ),
                                      if (isHallTriggered) ...[
                                        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 2)),
                                        Container(
                                          width: ResponsiveUtils.responsiveSpacing(context, 4),
                                          height: ResponsiveUtils.responsiveSpacing(context, 4),
                                          decoration: BoxDecoration(
                                            color: Theme.of(context).colorScheme.primary,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, spacing)),
                          // Right voltage
                          Expanded(
                            child: _buildVoltageReading(
                              context,
                              'Right Sensor',
                              rightVoltage,
                              Icons.chevron_right,
                              isTriggered: isHallTriggered,
                              hallSensorState: hallSensorState,
                            ),
                          ),
                        ],
                      );
                    }
                  },
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVoltageReading(
    BuildContext context,
    String label,
    double voltage,
    IconData directionIcon, {
    bool isTriggered = false,
    int hallSensorState = 0,
  }) {
    // Calculate voltage percentage within operating range (1.55V - 1.85V)
    final voltagePercent = ((voltage - 1.55) / 0.3).clamp(0.0, 1.0);
    final isInNormalRange = voltage >= 1.55 && voltage <= 1.85;
    
    return Container(
      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, 6)),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(ResponsiveUtils.responsiveBorderRadius(context, 6)),
        border: isTriggered 
            ? Border.all(color: Theme.of(context).colorScheme.primary, width: 2)
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Compact label and voltage in one row
          Text(
            label.split(' ')[0], // Just "Left" or "Right"
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
              fontSize: (Theme.of(context).textTheme.labelSmall!.fontSize! * 0.85) * 
                       ResponsiveUtils.responsiveFontScale(context),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 2)),
          
          // Voltage value
          Text(
            '${voltage.toStringAsFixed(3)}V',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: isInNormalRange
                  ? Theme.of(context).colorScheme.onSurface
                  : Theme.of(context).colorScheme.error,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
              fontSize: (Theme.of(context).textTheme.titleSmall!.fontSize! * 0.9) * 
                       ResponsiveUtils.responsiveFontScale(context),
            ),
            textAlign: TextAlign.center,
          ),
          
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 3)),
          
          // Compact voltage bar indicator
          Container(
            height: ResponsiveUtils.responsiveSpacing(context, 3),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(ResponsiveUtils.responsiveBorderRadius(context, 2)),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: voltagePercent,
              child: Container(
                decoration: BoxDecoration(
                  color: isInNormalRange
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.error,
                  borderRadius: BorderRadius.circular(ResponsiveUtils.responsiveBorderRadius(context, 2)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

}