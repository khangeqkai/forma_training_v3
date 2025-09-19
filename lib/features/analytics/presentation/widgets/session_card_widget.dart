import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/component_heights.dart';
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
    final sessionDisplayService = SessionDisplayService();
    final sessionTitle = 'Max Pull - ${sessionDisplayService.formatDate(session.createdAt)}';
    
    return SizedBox(
      height: ResponsiveUtils.isSmallMobile(context) 
          ? AppComponentHeights.trainingCardSmall 
          : AppComponentHeights.trainingCardStandard,
      width: double.infinity,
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
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.isMobile(context)
                        ? AppSpacing.lg
                        : AppSpacing.xl,
                    vertical: ResponsiveUtils.isMobile(context)
                        ? AppSpacing.md
                        : AppSpacing.lg,
                  ),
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
                                  .headlineSmall
                                  ?.copyWith(
                                    fontSize:
                                        (ResponsiveUtils.isSmallMobile(context)
                                                ? 16
                                                : 18) *
                                            ResponsiveUtils.responsiveFontScale(
                                                context),
                                    color: Theme.of(context).colorScheme.primary,
                                    height: 1.0,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            
                            const SizedBox(height: 2),
                            
                            // Max pull values (moved up)
                            Text(
                              'Left: ${session.maxPullLeft.toStringAsFixed(1)}kg • Right: ${session.maxPullRight.toStringAsFixed(1)}kg',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    fontSize:
                                        (ResponsiveUtils.isSmallMobile(context)
                                                ? 11
                                                : 12) *
                                            ResponsiveUtils.responsiveFontScale(
                                                context),
                                    color: Theme.of(context).colorScheme.primary,
                                    height: 1.2,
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
                                      width: ResponsiveUtils.isSmallMobile(context) ? 6 : 8,
                                      height: ResponsiveUtils.isSmallMobile(context) ? 6 : 8,
                                      decoration: BoxDecoration(
                                        color: sessionDisplayService.parseDeviceColor(
                                          session.deviceColorHex!, 
                                          Theme.of(context).colorScheme.primary
                                        ),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
                                          width: 0.5,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 4)),
                                  ],
                                  // Device name and size
                                  Expanded(
                                    child: Text(
                                      sessionDisplayService.buildDeviceDisplayText(session),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontSize:
                                                (ResponsiveUtils.isSmallMobile(context)
                                                        ? 10
                                                        : 11) *
                                                    ResponsiveUtils.responsiveFontScale(
                                                        context),
                                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                                            height: 1.2,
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
                                    .bodySmall
                                    ?.copyWith(
                                      fontSize:
                                          (ResponsiveUtils.isSmallMobile(context)
                                                  ? 10
                                                  : 11) *
                                              ResponsiveUtils.responsiveFontScale(
                                                  context),
                                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                                      height: 1.2,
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
                                    .bodySmall
                                    ?.copyWith(
                                      fontSize:
                                          (ResponsiveUtils.isSmallMobile(context)
                                                  ? 10
                                                  : 11) *
                                              ResponsiveUtils.responsiveFontScale(
                                                  context),
                                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                                      height: 1.2,
                                    ),
                                maxLines: 2,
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
                          width: ResponsiveUtils.responsiveIconSize(context, 40),
                          height: ResponsiveUtils.responsiveIconSize(context, 40),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(ResponsiveUtils.responsiveBorderRadius(context, 8)),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.error.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Icon(
                            Icons.delete_outline,
                            color: Theme.of(context).colorScheme.error,
                            size: ResponsiveUtils.responsiveIconSize(context, 24),
                          ),
                        ),
                      ),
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
}