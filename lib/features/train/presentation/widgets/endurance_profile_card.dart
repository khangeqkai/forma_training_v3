import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';

class EnduranceProfileCard extends ConsumerWidget {
  final EnduranceProfileEntity profile;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const EnduranceProfileCard({
    super.key,
    required this.profile,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    
    return Container(
      constraints: const BoxConstraints(
        minWidth: 300,
        maxWidth: 400,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
            ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(
                  ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
              border: Border.all(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                width: 0.5,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(
                    ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
                child: Padding(
                  padding: EdgeInsets.all(
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildHeader(context),
                      SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                      _buildSetsAndRepsSection(context),
                      SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                      _buildProfileDetails(context, ref),
                      SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                      _buildStartButton(context),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile.name,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 18 * ResponsiveUtils.responsiveFontScale(context),
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (profile.isDefault) ...[
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                    vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(
                      ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                    ),
                  ),
                  child: Text(
                    'DEFAULT',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.secondary,
                      fontSize: 10 * ResponsiveUtils.responsiveFontScale(context),
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        // Show edit and delete buttons for non-default profiles
        if (!profile.isDefault && (onEdit != null || onDelete != null)) ...[
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Row(
            children: [
              // Edit button
              if (onEdit != null) ...[
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onEdit,
                    borderRadius: BorderRadius.circular(
                      ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                    ),
                    child: Container(
                      width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
                      height: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(
                          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                        ),
                      ),
                      child: Icon(
                        Icons.edit_outlined,
                        color: Theme.of(context).colorScheme.primary,
                        size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.medium),
                      ),
                    ),
                  ),
                ),
              ],
              
              // Delete button
              if (onDelete != null) ...[
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onDelete,
                    borderRadius: BorderRadius.circular(
                      ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                    ),
                    child: Container(
                      width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
                      height: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.extraLarge),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.error.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(
                          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                        ),
                      ),
                      child: Icon(
                        Icons.delete_outline,
                        color: Theme.of(context).colorScheme.error,
                        size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.medium),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildProfileDetails(BuildContext context, WidgetRef ref) {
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
        _buildDetailRow(
          context,
          icon: Icons.bolt,
          label: profile.powerMode.displayName,
          value: powerValue,
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        _buildDetailRow(
          context,
          icon: Icons.spa,
          label: 'Rest Duration',
          value: formatDuration(profile.restDurationSeconds),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        _buildDetailRow(
          context,
          icon: Icons.timer_off,
          label: 'Rest Between Sets',
          value: formatDuration(profile.restBetweenSetsSeconds),
        ),
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        _buildDetailRow(
          context,
          icon: Icons.sign_language,
          label: 'Target Hands',
          value: profile.targetHands.displayName,
        ),
        // Show device information if available
        if (profile.preferredDeviceId != null) ...[
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          _buildDetailRow(
            context,
            icon: Icons.fitness_center,
            label: 'Training Device',
            value: deviceDisplayValue!,
          ),
        ],
      ],
    );
  }

  Widget _buildDetailRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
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

  Widget _buildSetsAndRepsSection(BuildContext context) {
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

  Widget _buildStartButton(BuildContext context) {
    // Check if profile is orphaned (device missing)
    final isOrphaned = _isProfileOrphaned(context);
    final isEnabled = onTap != null && !isOrphaned;
    
    return Column(
      children: [
        // Show device missing warning if profile is orphaned
        if (isOrphaned) ...[
          _buildDeviceMissingWarning(context),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        ],
        
        Container(
          width: double.infinity,
          height: ResponsiveUtils.isSmallMobile(context) 
              ? AppComponentHeights.buttonMedium 
              : AppComponentHeights.buttonLarge,
          decoration: BoxDecoration(
            gradient: isEnabled 
                ? LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.8),
                      Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.6),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                      Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.button),
            ),
            boxShadow: isEnabled ? [
              BoxShadow(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ] : [],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: isEnabled ? onTap : null,
              borderRadius: BorderRadius.circular(
                ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.button),
              ),
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isOrphaned ? Icons.warning_rounded : Icons.flash_on_rounded,
                      color: isEnabled 
                          ? Theme.of(context).colorScheme.primary 
                          : Theme.of(context).colorScheme.outline,
                      size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.medium),
                    ),
                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                    Text(
                      isOrphaned ? 'Select Device' : 'Start Training',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: isEnabled 
                            ? Theme.of(context).colorScheme.primary 
                            : Theme.of(context).colorScheme.outline,
                        fontSize: 16 * ResponsiveUtils.responsiveFontScale(context),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Check if the profile is orphaned (device missing for percentage modes)
  bool _isProfileOrphaned(BuildContext context) {
    // For manual mode, no device is needed
    if (profile.powerMode == PowerMode.manual) {
      return false;
    }
    
    // For percentage modes, need a valid device
    return profile.preferredDeviceId == null;
  }

  /// Build device missing warning banner
  Widget _buildDeviceMissingWarning(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
        ),
        border: Border.all(
          color: Theme.of(context).colorScheme.error.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_rounded,
            color: Theme.of(context).colorScheme.onErrorContainer,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.small),
          ),
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Expanded(
            child: Text(
              'Device missing - Select a device to continue',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onErrorContainer,
                fontSize: 12 * ResponsiveUtils.responsiveFontScale(context),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}