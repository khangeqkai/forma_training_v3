import '../analytics_strings.dart';
import 'insight_force_format.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../services/session_display_service.dart';

class SessionCardWidget extends ConsumerWidget {
  final MaxPullSessionEntity session;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const SessionCardWidget({
    super.key,
    required this.session,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final force = InsightForceFormat.watch(ref);
    final sessionDisplayService = SessionDisplayService();
    final sessionTitle = AnalyticsStrings.maxPullOn(sessionDisplayService.formatDate(session.createdAt));
    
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
onTap: onTap,
child: Row(
                    children: [
                      // Session details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Session title
                            Text(
                              sessionTitle,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            
                            const SizedBox(height: 2),
                            
                            // Max pull values (moved up)
                            Text(
                              AnalyticsStrings.leftRightForce(
                                  force.withUnit(session.maxPullLeft, gap: ''),
                                  force.withUnit(session.maxPullRight,
                                      gap: '')),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                            
                            const SizedBox(height: 2),
                            
                            // Device info with color dot (moved down)
                            if (session.deviceName != null)
                              Row(
                                children: [
                                  // Device color dot
                                  if (session.deviceColorHex != null) ...[ 
                                    Container(
                                      width: ResponsiveUtils.isSmallMobile(context) ? AppSpacing.xs : AppSpacing.sm,
                                      height: ResponsiveUtils.isSmallMobile(context) ? AppSpacing.xs : AppSpacing.sm,
                                      decoration: BoxDecoration(
                                        color: sessionDisplayService.parseDeviceColor(
                                          session.deviceColorHex!, 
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
                                      sessionDisplayService.buildDeviceDisplayText(session),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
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
                                    .labelMedium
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
                                    .labelMedium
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
                        onTap: onDelete,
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