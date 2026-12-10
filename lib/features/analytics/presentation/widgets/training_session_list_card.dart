import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../domain/entities/training_session_analytics_entity.dart';
import '../pages/training_session_overview_page.dart';
import '../services/session_display_service.dart';
import 'delete_training_session_dialog.dart';

/// A structured training session in the session list.
class TrainingSessionListCard extends StatelessWidget {
  const TrainingSessionListCard({super.key, required this.session});

  final TrainingSessionAnalyticsEntity session;

  @override
  Widget build(BuildContext context) {
  final sessionDisplayService = SessionDisplayService();

  return SizedBox(
    height: ResponsiveUtils.isSmallMobile(context)
        ? AppComponentHeights.trainingCardSmall
        : AppComponentHeights.trainingCardStandard,
    width: double.infinity,
    child: GlassCard(
borderRadius: AppBorderRadius.lg,
padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.isMobile(context)
                      ? AppSpacing.lg
                      : AppSpacing.xl,
                  vertical: ResponsiveUtils.isMobile(context)
                      ? AppSpacing.md
                      : AppSpacing.lg,
                ),
onTap: () {
                // Navigate to training session overview
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => TrainingSessionOverviewPage(
                      sessionId: session.id,
                    ),
                  ),
                );
              },
child: Row(
                  children: [
                    // Session details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                    // Session title (adaptive font size for long names)
                    Text(
                      '${session.trainingProfileSnapshot.name} - ${sessionDisplayService.formatDate(session.completedAt)}',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 2),

                    // Reps and duration
                    Text(
                      '${session.completedRepsCount}/${session.totalRepsCount} reps • ${(session.actualDurationSeconds ~/ 60)}:${(session.actualDurationSeconds % 60).toInt().toString().padLeft(2, '0')}',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                    ),

                    const SizedBox(height: 2),

                    // Device info with color dot
                    if (session.deviceSnapshot case final device?)
                      Row(
                        children: [
                          // Device color dot
                          ...[
                            Container(
                              width: ResponsiveUtils.isSmallMobile(context) ? AppSpacing.xs : AppSpacing.sm,
                              height: ResponsiveUtils.isSmallMobile(context) ? AppSpacing.xs : AppSpacing.sm,
                              decoration: BoxDecoration(
                                color: sessionDisplayService.parseDeviceColor(
                                  device.colorHex,
                                  Theme.of(context).colorScheme.primary
                                ),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x20),
                                  width: 0.5,
                                ),
                              ),
                            ),
                            SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                          ],
                          // Device name and size
                          Expanded(
                            child: Text(
                              '${device.name} • ${device.sizeMm}mm',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x70),
                                  ),
                            ),
                          ),
                        ],
                      ),

                    // Session rating (difficulty)
                    if (session.sessionRating.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        sessionDisplayService.getSessionRatingDisplayName(session.sessionRating),
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x80),
                            ),
                      ),
                    ],

                    // Session notes (below difficulty)
                    if (session.notes?.isNotEmpty == true) ...[
                      const SizedBox(height: 2),
                      Text(
                        session.notes!,
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x70),
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                        ],
                      ),
                    ),

                    // Delete button
                    GestureDetector(
                      onTap: () => showDialog(
                        context: context,
                        builder: (_) =>
                            DeleteTrainingSessionDialog(session: session),
                      ),
                      child: Container(
                        width: ResponsiveUtils.responsiveIconSize(context, AppComponentHeights.buttonSmall),
                        height: ResponsiveUtils.responsiveIconSize(context, AppComponentHeights.buttonSmall),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.error.withValues(alpha: AppOpacity.x10),
                          borderRadius: BorderRadius.circular(ResponsiveUtils.responsiveBorderRadius(context, 8)),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.error.withValues(alpha: AppOpacity.x30),
                            width: 1,
                          ),
                        ),
                        child: Icon(
                          Icons.delete_outline,
                          color: Theme.of(context).colorScheme.error,
                          size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
                        ),
                      ),
                    ),
                  ],
                ),
),
  );
  }
}
