import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../../climbing_metrics/presentation/controllers/climbing_metrics_controller.dart';
import 'profile_picture_widget.dart';
import '../profile_strings.dart';
import '../../../../core/widgets/glass_card.dart';
import '../pages/edit_profile_page.dart';
import '../utils/body_measurements_format.dart';

class ProfileInfoCard extends ConsumerStatefulWidget {
  final UserProfileEntity profile;
  final bool isMetricUnits;

  const ProfileInfoCard({
    super.key,
    required this.profile,
    required this.isMetricUnits,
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

  /// "Not set" only when the metrics are loaded and hold no grade; before
  /// that the grade is unknown, not absent.
  String _gradeText(ClimbingMetricsState state, String? grade) {
    if (state.metrics == null) {
      return state.error != null
          ? ProfileStrings.gradeLoadFailed
          : ProfileStrings.gradeLoading;
    }
    return grade == null || grade.isEmpty ? ProfileStrings.gradeNotSet : grade;
  }

  @override
  Widget build(BuildContext context) {
    final climbingMetricsState = ref.watch(climbingMetricsControllerProvider);
    final theme = Theme.of(context);

    return GlassCard(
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
                          size: AppComponentSizes.profileImage,
                        ),
                        AppSizedBox.widthMd,
                        // Name and details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.profile.name,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              AppSizedBox.heightSm,
                              Text(
                                widget.profile.username != null && widget.profile.username!.isNotEmpty
                                    ? '#${widget.profile.username}, ${widget.profile.age}'
                                    : '${widget.profile.age}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w400,
                                  color: theme.colorScheme.primary.withValues(alpha: AppOpacity.x80),
                                ),
                              ),
                              AppSizedBox.heightXs,
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      ProfileStrings.boulderGrade(_gradeText(climbingMetricsState, climbingMetricsState.metrics?.boulderingGrade)),
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: theme.colorScheme.primary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  AppSizedBox.widthMd,
                                  Flexible(
                                    child: Text(
                                      ProfileStrings.leadGrade(_gradeText(climbingMetricsState, climbingMetricsState.metrics?.sportClimbingGrade)),
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: theme.colorScheme.primary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              if (climbingMetricsState.metrics != null) ...[
                                AppSizedBox.heightXs,
                                Text(
                                  BodyMeasurementsFormat.heightAndWeight(
                                      climbingMetricsState.metrics!,
                                      widget.isMetricUnits),
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.primary
                                        .withValues(alpha: AppOpacity.x80),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    AppSizedBox.heightMd,
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const EditProfilePage(),
                          ),
                        ),
                        child: const Text(ProfileStrings.editProfile),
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
