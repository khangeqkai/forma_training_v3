import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../../climbing_metrics/presentation/controllers/climbing_metrics_controller.dart';

class ProfileInfoCard extends ConsumerStatefulWidget {
  final UserProfileEntity profile;
  final bool isMetricUnits;
  final VoidCallback onEdit;

  const ProfileInfoCard({
    super.key,
    required this.profile,
    required this.isMetricUnits,
    required this.onEdit,
  });

  @override
  ConsumerState<ProfileInfoCard> createState() => _ProfileInfoCardState();
}

class _ProfileInfoCardState extends ConsumerState<ProfileInfoCard> {
  @override
  void initState() {
    super.initState();
    // Load climbing metrics after the first frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(climbingMetricsControllerProvider.notifier)
          .getClimbingMetrics(widget.profile.userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final climbingMetricsState = ref.watch(climbingMetricsControllerProvider);
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: AppBorderRadii.card,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.glassOverlay,
            borderRadius: AppBorderRadii.card,
          ),
          child: Stack(
            children: [
              Padding(
                padding: AppEdgeInsets.xs.add(const EdgeInsets.all(2)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile header with image and name
                    Row(
                      children: [
                        // Profile image
                        Container(
                          width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.profileImageSize),
                          height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.profileImageSize),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: theme.colorScheme.primary.withValues(alpha: 0.1),
                          ),
                          child: Icon(
                            Icons.person,
                            size: ResponsiveUtils.responsiveIconSize(context, AppSpacing.profileIconSize),
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        AppSizedBox.widthMd,
                        // Name and details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.profile.name,
                                style: theme.textTheme.profileNameLarge.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontSize: ResponsiveUtils.responsiveFontScale(context) * AppFontSizes.profileNameLarge,
                                ),
                              ),
                              AppSizedBox.heightXs,
                              Transform.translate(
                                offset: const Offset(0, -8),
                                child: Text(
                                  widget.profile.username != null && widget.profile.username!.isNotEmpty
                                      ? '#${widget.profile.username}, ${widget.profile.age}'
                                      : '${widget.profile.age}',
                                  style: theme.textTheme.profileHashtag.copyWith(
                                    color: theme.colorScheme.primary.withValues(alpha: 0.8),
                                    fontSize: ResponsiveUtils.responsiveFontScale(context) * AppFontSizes.profileHashtag,
                                  ),
                                ),
                              ),
                              AppSizedBox.heightXs,
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      'Boulder: ${climbingMetricsState.metrics?.boulderingGrade ?? 'Not set'}',
                                      style: theme.textTheme.profileSubtitle.copyWith(
                                        color: theme.colorScheme.primary,
                                        fontSize: ResponsiveUtils.responsiveFontScale(context) * AppFontSizes.profileSubtitle,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  AppSizedBox.widthMd,
                                  Flexible(
                                    child: Text(
                                      'Lead: ${climbingMetricsState.metrics?.sportClimbingGrade ?? 'Not set'}',
                                      style: theme.textTheme.profileSubtitle.copyWith(
                                        color: theme.colorScheme.primary,
                                        fontSize: ResponsiveUtils.responsiveFontScale(context) * AppFontSizes.profileSubtitle,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Edit button positioned at the bottom right
              Positioned(
                bottom: 0,
                right: 0,
                child: IconButton(
                  onPressed: widget.onEdit,
                  icon: Icon(
                    Icons.edit_outlined,
                    color: theme.colorScheme.primary.withValues(alpha: 0.8),
                    size: ResponsiveUtils.responsiveIconSize(context, AppSpacing.profileEditIconSize),
                  ),
                  tooltip: 'Edit Profile',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
