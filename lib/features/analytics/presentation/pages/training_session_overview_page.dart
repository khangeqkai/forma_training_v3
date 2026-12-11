import '../analytics_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../domain/entities/training_session_analytics_entity.dart';
import '../providers/training_session_analytics_providers.dart';
import '../widgets/fade_and_fail_card.dart';
import '../widgets/session_comparison_card.dart';
import '../widgets/training_session_overview_widget.dart';
import '../widgets/unified_session_analytics_card_widget.dart';
import '../widgets/delete_training_session_dialog.dart';
import '../widgets/edit_training_session_note_dialog.dart';
import '../widgets/session_export_button.dart';
import '../widgets/common_ui_builders.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_dialog_route.dart';

class TrainingSessionOverviewPage extends ConsumerWidget {
  final String sessionId;

  const TrainingSessionOverviewPage({
    super.key,
    required this.sessionId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(trainingSessionByIdProvider(sessionId));
    final breakdownAsync =
        ref.watch(trainingBreakdownBySessionProvider(sessionId));

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Main content
              sessionAsync.when(
                data: (session) {
                  if (session == null) {
                    return _buildErrorState(context, 'Session not found');
                  }

                  // Wait for breakdown data before showing content
                  return breakdownAsync.when(
                    data: (breakdownRecords) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title and note
                          Padding(
                            padding: EdgeInsets.all(
                                ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.lg)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        session.trainingProfileSnapshot.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineMedium
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                    SessionExportButton.training(
                                      session: session,
                                      reps: breakdownRecords,
                                    ),
                                  ],
                                ),
                                // When and on what: the page is this one
                                // session, named after its workout
                                Text(
                                  AnalyticsStrings.sessionWhenAndWhere(
                                    CommonUIBuilders.formatSessionDateTime(
                                        session.startedAt),
                                    session.deviceSnapshot == null
                                        ? null
                                        : AnalyticsStrings.deviceWithSize(
                                            session.deviceSnapshot!.name,
                                            session.deviceSnapshot!.sizeMm
                                                .round()),
                                  ),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary
                                            .withValues(alpha: AppOpacity.x80),
                                      ),
                                ),
                                SizedBox(
                                    height: ResponsiveUtils.responsiveSpacing(
                                        context, AppSpacing.xs)),
                                // Note with edit button
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        session.notes?.isNotEmpty == true
                                            ? session.notes!
                                            : 'No note added',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary
                                                  .withValues(
                                                    alpha: session.notes
                                                                ?.isNotEmpty ==
                                                            true
                                                        ? 0.7
                                                        : 0.5,
                                                  ),
                                              fontStyle:
                                                  session.notes?.isNotEmpty ==
                                                          true
                                                      ? FontStyle.normal
                                                      : FontStyle.italic,
                                            ),
                                      ),
                                    ),
                                    SizedBox(
                                        width:
                                            ResponsiveUtils.responsiveSpacing(
                                                context, AppSpacing.xs)),
                                    // Edit icon button
                                    InkWell(
                                      onTap: () =>
                                          _showEditNoteDialog(context, session),
                                      borderRadius: BorderRadius.circular(AppBorderRadius.lg),
                                      child: Padding(
                                        padding: EdgeInsets.all(
                                          ResponsiveUtils.responsiveSpacing(
                                              context, AppSpacing.xs),
                                        ),
                                        child: Icon(
                                          Icons.edit,
                                          size: ResponsiveUtils
                                              .responsiveIconSize(context, AppIconSizes.sm),
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary
                                              .withValues(alpha: AppOpacity.x70),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Analytics content
                          Expanded(
                            child: SingleChildScrollView(
                              padding: EdgeInsets.fromLTRB(
                                ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.lg),
                                0,
                                ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.lg),
                                ResponsiveUtils.responsiveSpacing(
                                        context, AppSpacing.lg) +
                                    80,
                              ),
                              child: Column(
                                children: [
                                  // Compared with earlier runs of this workout
                                  SessionComparisonCard(sessionId: session.id),

                                  SizedBox(
                                      height: ResponsiveUtils.responsiveSpacing(
                                          context, AppSpacing.sm)),

                                  // Where force dropped and reps failed
                                  FadeAndFailCard(sessionId: session.id),

                                  SizedBox(
                                      height: ResponsiveUtils.responsiveSpacing(
                                          context, AppSpacing.sm)),

                                  // Set-by-Set Breakdown and Notes
                                  TrainingSessionOverviewWidget(
                                      session: session),

                                  SizedBox(
                                      height: ResponsiveUtils.responsiveSpacing(
                                          context, AppSpacing.sm)),

                                  // Unified Session Analytics Card
                                  UnifiedSessionAnalyticsCardWidget(
                                    session: session,
                                    breakdownRecords: breakdownRecords,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                    loading: () => Center(
                      child: CircularProgressIndicator(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    error: (_, __) => _buildErrorState(
                        context, 'Failed to load breakdown data'),
                  );
                },
                loading: () => Center(
                  child: CircularProgressIndicator(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                error: (error, stack) {
                  return _buildErrorState(
                      context, 'Failed to load session: $error');
                },
              ),
              // Back and Delete buttons
              sessionAsync.maybeWhen(
                data: (session) {
                  if (session == null) {
                    return UnifiedBottomBar.backOnly(
                      onPressed: () => Navigator.of(context).pop(),
                    );
                  }
                  return UnifiedBottomBar.backAndDelete(
                    onBack: () => Navigator.of(context).pop(),
                    onDelete: () => _showDeleteDialog(context, session),
                  );
                },
                orElse: () => UnifiedBottomBar.backOnly(
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(
      BuildContext context, TrainingSessionAnalyticsEntity session) {
    showGlassDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => DeleteTrainingSessionDialog(session: session),
    );
  }

  void _showEditNoteDialog(
      BuildContext context, TrainingSessionAnalyticsEntity session) {
    showGlassDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => EditTrainingSessionNoteDialog(
        sessionId: session.id,
        currentNote: session.notes,
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.xxl),
            color: Theme.of(context).colorScheme.error,
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
          Text(
            message,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
          ),
        ],
      ),
    );
  }
}
