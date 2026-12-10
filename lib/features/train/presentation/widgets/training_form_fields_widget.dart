import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/services/repetition_format_service.dart';
import '../train_strings.dart';

class TrainingFormFieldsWidget extends StatelessWidget {
  final TextEditingController nameController;
  final TrainingDeviceEntity? selectedDevice;
  final List<TrainingDeviceEntity> availableDevices;
  final TargetPowerMode selectedTargetPower;
  final int repetitionCount;
  final int totalDurationSeconds;
  final Function(TrainingDeviceEntity?) onDeviceChanged;
  final Function(TargetPowerMode) onTargetPowerChanged;

  const TrainingFormFieldsWidget({
    super.key,
    required this.nameController,
    required this.selectedDevice,
    required this.availableDevices,
    required this.selectedTargetPower,
    required this.repetitionCount,
    required this.totalDurationSeconds,
    required this.onDeviceChanged,
    required this.onTargetPowerChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Name Field
        _buildFieldLabel(context, TrainStrings.workoutName),
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        TextField(
          controller: nameController,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: colorScheme.primary,
              ),
          decoration: InputDecoration(
            hintText: TrainStrings.workoutNameHint,
            hintStyle: TextStyle(
              color: colorScheme.primary.withValues(alpha: AppOpacity.x40),
            ),
            filled: true,
            fillColor: colorScheme.surface.withValues(alpha: AppOpacity.x30),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppBorderRadius.md),
              borderSide: BorderSide(
                color: colorScheme.primary.withValues(alpha: AppOpacity.x30),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppBorderRadius.md),
              borderSide: BorderSide(
                color: colorScheme.primary.withValues(alpha: AppOpacity.x30),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppBorderRadius.md),
              borderSide: BorderSide(
                color: colorScheme.primary,
                width: 2,
              ),
            ),
          ),
        ),

        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

        // Training Device Field
        _buildFieldLabel(context, TrainStrings.deviceLabel),
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        _buildDeviceDropdown(context, colorScheme),

        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

        // Target Power Field
        _buildFieldLabel(context, TrainStrings.targetLabel),
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        _buildTargetPowerDropdown(context, colorScheme),

        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

        // Repetition Matrix Label with summary
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildFieldLabel(context, TrainStrings.repsLabel),
            if (repetitionCount > 0)
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal:
                      ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                  vertical:
                      ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: AppOpacity.x20),
                  borderRadius: BorderRadius.circular(AppBorderRadius.md),
                ),
                child: Text(
                  '$repetitionCount reps • ${RepetitionFormatService.formatTotalDuration(totalDurationSeconds)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
          ],
        ),
        SizedBox(
            height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
      ],
    );
  }

  Widget _buildFieldLabel(BuildContext context, String label) {
    return Text(
      label,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
    );
  }

  Widget _buildDeviceDropdown(BuildContext context, ColorScheme colorScheme) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: AppOpacity.x30),
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: AppOpacity.x30),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<TrainingDeviceEntity>(
          isExpanded: true,
          value: selectedDevice,
          hint: Padding(
            padding: EdgeInsets.symmetric(
                horizontal:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            child: Text(
              TrainStrings.selectADevice,
              style: TextStyle(
                color: colorScheme.primary.withValues(alpha: AppOpacity.x40),
              ),
            ),
          ),
          dropdownColor: colorScheme.surface,
          icon: Padding(
            padding: EdgeInsets.only(
                right:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            child: Icon(Icons.arrow_drop_down, color: colorScheme.primary),
          ),
          items: availableDevices.map((device) {
            return DropdownMenuItem<TrainingDeviceEntity>(
              value: device,
              child: Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.md)),
                child: Text(
                  device.displayString,
                  style: TextStyle(color: colorScheme.primary),
                ),
              ),
            );
          }).toList(),
          onChanged: onDeviceChanged,
        ),
      ),
    );
  }

  Widget _buildTargetPowerDropdown(
      BuildContext context, ColorScheme colorScheme) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: AppOpacity.x30),
        borderRadius: BorderRadius.circular(AppBorderRadius.md),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: AppOpacity.x30),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<TargetPowerMode>(
          value: selectedTargetPower,
          isExpanded: true,
          dropdownColor: colorScheme.surface,
          icon: Padding(
            padding: EdgeInsets.only(
                right:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            child: Icon(Icons.arrow_drop_down, color: colorScheme.primary),
          ),
          items: [
            DropdownMenuItem(
              value: TargetPowerMode.percentMaxPull,
              child: Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.md)),
                child: Text(
                  RepetitionFormatService.getTargetPowerString(
                      TargetPowerMode.percentMaxPull),
                  style: TextStyle(color: colorScheme.primary),
                ),
              ),
            ),
            DropdownMenuItem(
              value: TargetPowerMode.manual,
              child: Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.md)),
                child: Text(
                  RepetitionFormatService.getTargetPowerString(
                      TargetPowerMode.manual),
                  style: TextStyle(color: colorScheme.primary),
                ),
              ),
            ),
            DropdownMenuItem(
              value: TargetPowerMode.percentTodaysMaxPull,
              child: Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.md)),
                child: Text(
                  RepetitionFormatService.getTargetPowerString(
                      TargetPowerMode.percentTodaysMaxPull),
                  style: TextStyle(color: colorScheme.primary),
                ),
              ),
            ),
          ],
          onChanged: (TargetPowerMode? newValue) {
            if (newValue != null) {
              onTargetPowerChanged(newValue);
            }
          },
        ),
      ),
    );
  }
}
