import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';

class EnduranceProfileDetailsSection extends ConsumerWidget {
  final EnduranceProfileEntity profile;

  const EnduranceProfileDetailsSection({
    super.key,
    required this.profile,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Calculate power range based on mode
    String powerValue;
    if (profile.setsConfig.isNotEmpty) {
      if (profile.powerMode == PowerMode.manual) {
        final minKg = (profile.manualPowerKg * profile.setsConfig.map((s) => s.power).reduce((a, b) => a < b ? a : b) / 100).round();
        final maxKg = (profile.manualPowerKg * profile.setsConfig.map((s) => s.power).reduce((a, b) => a > b ? a : b) / 100).round();
        powerValue = minKg == maxKg ? '${minKg}kg' : '${minKg}kg - ${maxKg}kg';
      } else {
        final minPercent = profile.setsConfig.map((s) => s.power).reduce((a, b) => a < b ? a : b);
        final maxPercent = profile.setsConfig.map((s) => s.power).reduce((a, b) => a > b ? a : b);
        powerValue = minPercent == maxPercent ? '$minPercent%' : '$minPercent% - $maxPercent%';
      }
    } else {
      powerValue = profile.powerMode == PowerMode.manual ? '0kg' : '0%';
    }
    
    // Format durations to show minutes:seconds
    String formatDuration(int seconds) {
      final minutes = seconds ~/ 60;
      final remainingSeconds = seconds % 60;
      if (minutes > 0) {
        return '${minutes}m ${remainingSeconds}s';
      }
      return '${seconds}s';
    }

    // Get device information if preferredDeviceId is set
    final deviceState = ref.watch(trainingDeviceControllerProvider);
    final selectedDevice = profile.preferredDeviceId != null 
        ? deviceState.devices.where((device) => device.id == profile.preferredDeviceId).firstOrNull
        : null;
    
    final deviceDisplayValue = profile.preferredDeviceId != null 
        ? (deviceState.isLoading 
            ? 'Loading...' 
            : (selectedDevice?.nickname ?? 'Device Not Found'))
        : null;

    return Column(
      children: [
        ProfileDetailRow(
          icon: Icons.bolt,
          label: profile.powerMode.displayName,
          value: powerValue,
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        ProfileDetailRow(
          icon: Icons.spa,
          label: 'Rest Duration',
          value: formatDuration(profile.restDurationSeconds),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        ProfileDetailRow(
          icon: Icons.timer_off,
          label: 'Rest Between Sets',
          value: formatDuration(profile.restBetweenSetsSeconds),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        ProfileDetailRow(
          icon: Icons.sign_language,
          label: 'Target Hands',
          value: profile.targetHands.displayName,
        ),
        // Show device information if available
        if (profile.preferredDeviceId != null) ...[
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          ProfileDetailRow(
            icon: Icons.fitness_center,
            label: 'Training Device',
            value: deviceDisplayValue!,
          ),
        ],
      ],
    );
  }
}

class ProfileDetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const ProfileDetailRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
        ),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, 6)),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(
                ResponsiveUtils.responsiveBorderRadius(context, 6),
              ),
            ),
            child: Icon(
              icon,
              color: Theme.of(context).colorScheme.primary,
              size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.small),
            ),
          ),
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                fontSize: 13 * ResponsiveUtils.responsiveFontScale(context),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
              vertical: ResponsiveUtils.responsiveSpacing(context, 2),
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(
                ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
              ),
            ),
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 13 * ResponsiveUtils.responsiveFontScale(context),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EnduranceSetsAndRepsSection extends StatelessWidget {
  final EnduranceProfileEntity profile;

  const EnduranceSetsAndRepsSection({
    super.key,
    required this.profile,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
      child: Row(
        children: [
          // Sets section (left)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sets',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 16 * ResponsiveUtils.responsiveFontScale(context),
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                Center(
                  child: Text(
                    profile.sets.toString(),
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 60 * ResponsiveUtils.responsiveFontScale(context),
                      fontWeight: FontWeight.w500,
                      height: 1.0,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Hold Duration section (right)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hold Duration',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 16 * ResponsiveUtils.responsiveFontScale(context),
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                Center(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: profile.workDurationSeconds.toString(),
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontSize: 60 * ResponsiveUtils.responsiveFontScale(context),
                            fontWeight: FontWeight.w500,
                            height: 1.0,
                          ),
                        ),
                        TextSpan(
                          text: 's',
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontSize: 30 * ResponsiveUtils.responsiveFontScale(context),
                            fontWeight: FontWeight.w400,
                            height: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}