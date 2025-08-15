import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/endurance_profile_entity.dart';

class EnduranceProfileCard extends StatelessWidget {
  final EnduranceProfileEntity profile;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;

  const EnduranceProfileCard({
    super.key,
    required this.profile,
    this.onTap,
    this.onEdit,
  });


  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 520, // Increased height to accommodate rest between sets
      width: 368,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
            ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(
                  ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card)),
              border: Border.all(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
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
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(context),
                      SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                      _buildSetsAndRepsSection(context),
                      SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                      Expanded(
                        child: _buildProfileDetails(context),
                      ),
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
        Container(
          width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.large),
          height: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.large),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
            ),
          ),
          child: Icon(
            Icons.timer,
            color: Theme.of(context).colorScheme.primary,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.medium),
          ),
        ),
        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile.name,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: profile.isDefault 
                      ? 16 * ResponsiveUtils.responsiveFontScale(context)
                      : 20 * ResponsiveUtils.responsiveFontScale(context),
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (profile.isDefault) ...[
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                    vertical: ResponsiveUtils.responsiveSpacing(context, 2),
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(
                      ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                    ),
                  ),
                  child: Text(
                    'DEFAULT',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                      fontSize: 10 * ResponsiveUtils.responsiveFontScale(context),
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        // Only show edit button for non-default profiles
        if (onEdit != null && !profile.isDefault) ...[
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onEdit,
              borderRadius: BorderRadius.circular(
                ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
              ),
              child: Container(
                padding: EdgeInsets.all(
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(
                    ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                  ),
                ),
                child: Icon(
                  Icons.edit,
                  color: Theme.of(context).colorScheme.primary,
                  size: ResponsiveUtils.responsiveIconSize(context, 20),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildProfileDetails(BuildContext context) {
    // Calculate power value based on mode
    String powerValue;
    if (profile.powerMode == PowerMode.manual) {
      powerValue = '${profile.manualPowerKg}kg';
    } else {
      powerValue = '${profile.maxPowerPercentage}%';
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

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildDetailRow(
          context,
          icon: Icons.bolt,
          label: profile.powerMode.displayName,
          value: powerValue,
        ),
        _buildDetailRow(
          context,
          icon: Icons.play_arrow,
          label: 'Work Duration',
          value: formatDuration(profile.workDurationSeconds),
        ),
        _buildDetailRow(
          context,
          icon: Icons.pause,
          label: 'Rest Duration',
          value: formatDuration(profile.restDurationSeconds),
        ),
        _buildDetailRow(
          context,
          icon: Icons.timer_off,
          label: 'Rest Between Sets',
          value: formatDuration(profile.restBetweenSetsSeconds),
        ),
        _buildDetailRow(
          context,
          icon: Icons.pan_tool,
          label: 'Target Hands',
          value: profile.targetHands.displayName,
        ),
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
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
            size: ResponsiveUtils.responsiveIconSize(context, 20),
          ),
          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                fontSize: 14 * ResponsiveUtils.responsiveFontScale(context),
              ),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontSize: 16 * ResponsiveUtils.responsiveFontScale(context),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSetsAndRepsSection(BuildContext context) {
    return Row(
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
                  fontFamily: 'Poppins',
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
        // Reps section (right)
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reps',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 16 * ResponsiveUtils.responsiveFontScale(context),
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
              Center(
                child: Text(
                  profile.reps.toString(),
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
      ],
    );
  }

  Widget _buildStartButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: AppComponentHeights.buttonLarge,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.68),
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.button),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(
            ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.button),
          ),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.flash_on,
                  color: Theme.of(context).colorScheme.primary,
                  size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.medium),
                ),
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                Text(
                  'Let\'s go!',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 16 * ResponsiveUtils.responsiveFontScale(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}