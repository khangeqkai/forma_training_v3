import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../../climbing_metrics/presentation/controllers/climbing_metrics_controller.dart';
import 'profile_picture_widget.dart';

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
        filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
        child: Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: AppBorderRadii.card,
            border: Border.all(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              width: 0.5,
            ),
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
                        ProfilePictureWidget(
                          profilePictureUrl: widget.profile.profilePictureUrl,
                          size: AppSpacing.profileImageSize,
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
                              AppSizedBox.heightSm,
                              Text(
                                widget.profile.username != null && widget.profile.username!.isNotEmpty
                                    ? '#${widget.profile.username}, ${widget.profile.age}'
                                    : '${widget.profile.age}',
                                style: theme.textTheme.profileHashtag.copyWith(
                                  color: theme.colorScheme.primary.withValues(alpha: 0.8),
                                  fontSize: ResponsiveUtils.responsiveFontScale(context) * AppFontSizes.profileHashtag,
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
