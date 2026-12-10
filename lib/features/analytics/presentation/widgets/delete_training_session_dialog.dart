import '../analytics_strings.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../domain/entities/training_session_analytics_entity.dart';
import '../providers/training_session_delete_provider.dart';
import '../controllers/paginated_training_sessions_controller.dart';
import '../providers/training_session_analytics_providers.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../providers/workout_insight_providers.dart';

class DeleteTrainingSessionDialog extends ConsumerWidget {
  final TrainingSessionAnalyticsEntity session;

  const DeleteTrainingSessionDialog({
    super.key,
    required this.session,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;

    return GlassDialog(
      minHeight: AppComponentHeights.dialogMinimum,
      maxHeight: MediaQuery.of(context).size.height * 0.8,
      child: Padding(
        padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Delete Icon
            Container(
              padding: EdgeInsets.all(
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colorScheme.errorContainer.withValues(alpha: AppOpacity.x30),
                    colorScheme.error.withValues(alpha: AppOpacity.x20),
                  ],
                ),
                borderRadius: BorderRadius.circular(AppBorderRadius.lg),
              ),
              child: Icon(
                Icons.delete_outline,
                color: colorScheme.error,
                size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
              ),
            ),

            SizedBox(
                height:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

            // Title
            Text(
              AnalyticsStrings.deleteTrainingSession,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
              textAlign: TextAlign.center,
            ),

            SizedBox(
                height:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

            // Content
            Text(
              AnalyticsStrings.areYouSureYouWantTo2,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: AppOpacity.x80),
                  ),
              textAlign: TextAlign.center,
            ),

            SizedBox(
                height:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

            // Session info container
            Container(
              padding: EdgeInsets.all(
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colorScheme.error.withValues(alpha: AppOpacity.x05),
                    colorScheme.errorContainer.withValues(alpha: AppOpacity.x05),
                  ],
                ),
                borderRadius: BorderRadius.circular(AppBorderRadius.md),
                border: Border.all(
                  color: colorScheme.error.withValues(alpha: AppOpacity.x20),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session.trainingProfileSnapshot.name,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.error,
                        ),
                  ),
                  SizedBox(
                      height: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.xs)),
                  Text(
                    AnalyticsStrings.completedOn(_formatDate(session.completedAt)),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.error.withValues(alpha: AppOpacity.x80),
                        ),
                  ),
                  SizedBox(
                      height: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.xs)),
                  Text(
                    AnalyticsStrings.durationLabel(session.formattedDuration),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.error.withValues(alpha: AppOpacity.x80),
                        ),
                  ),
                ],
              ),
            ),

            SizedBox(
                height:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

            // Warning text
            Text(
              AnalyticsStrings.thisActionCannotBeUndone,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.center,
            ),

            SizedBox(
                height:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

            // Action Buttons
            Row(
              children: [
                // Cancel Button
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(AppStrings.cancel),
                  ),
                ),

                SizedBox(
                    width: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.md)),

                // Delete Button
                Expanded(
                  child: FilledButton(
                    onPressed: () => _handleDelete(context, ref),
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.error,
                      foregroundColor: colorScheme.onError,
                    ),
                    child: const Text(AppStrings.delete),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  void _handleDelete(BuildContext context, WidgetRef ref) {
    // The dialog is gone before the delete ends, so nothing below may touch
    // its context or ref: use the container and the navigator instead.
    final container = ProviderScope.containerOf(context);
    final navigator = Navigator.of(context);
    navigator.pop();
    _deleteSession(container, navigator);
  }

  Future<void> _deleteSession(
      ProviderContainer container, NavigatorState navigator) async {
    final context = navigator.context;
    try {
      // Call the provider and wait for the result
      final asyncValue = await container
          .read(deleteTrainingSessionProvider(session.id).future);

      // The provider returns Either<Failure, void>
      asyncValue.fold(
        (failure) {
          SnackBarService.showError(
            context,
            'Failed to delete session: ${failure.message}',
          );
        },
        (_) {
          // Invalidate providers to refresh the lists
          container.invalidate(paginatedTrainingSessionsControllerProvider);
          container.invalidate(trainingSessionByIdProvider);
          // Other sessions compare against the deleted one.
          container.invalidate(workoutHistoryProvider);

          SnackBarService.showSuccess(
            context,
            'Training session deleted successfully',
          );
          // Pop the overview page to go back to the list (if we're on the overview page)
          if (navigator.canPop()) {
            navigator.pop();
          }
        },
      );
    } catch (e) {
      // The root navigator's context outlives the dialog.
      SnackBarService.showError(
        // ignore: use_build_context_synchronously
        context,
        'Error deleting session: $e',
      );
    }
  }
}
