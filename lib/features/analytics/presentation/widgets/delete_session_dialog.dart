import '../analytics_strings.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../../train/domain/usecases/delete_max_pull_session_usecase.dart';
import '../../../train/presentation/providers/max_pull_session_providers.dart';
import '../controllers/paginated_sessions_controller.dart';
import '../services/session_display_service.dart';
import '../../../../core/widgets/glass_panel.dart';

class DeleteSessionDialog extends ConsumerWidget {
  final MaxPullSessionEntity session;

  /// Called once the session is deleted, e.g. to leave its detail page.
  final VoidCallback? onDeleted;

  const DeleteSessionDialog({
    super.key,
    required this.session,
    this.onDeleted,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionDisplayService = SessionDisplayService();
    final colorScheme = Theme.of(context).colorScheme;
    
    return GlassDialog(
      minHeight: AppComponentHeights.dialogMinimum,
      maxHeight: MediaQuery.of(context).size.height * 0.8,
      child: Padding(
        padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Delete Icon
            Container(
              padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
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
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            
            // Title
            Text(
              AnalyticsStrings.deleteSession,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            
            // Content
            Text(
              AnalyticsStrings.areYouSureYouWantTo,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: AppOpacity.x80),
              ),
              textAlign: TextAlign.center,
            ),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            
            // Session info container
            Container(
              padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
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
                    AnalyticsStrings.maxPullOn(sessionDisplayService.formatDate(session.createdAt)),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.error,
                    ),
                  ),
                  if (session.deviceName != null) ...[ 
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                    Text(
                      AnalyticsStrings.deviceLabel(session.deviceName!),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.error.withValues(alpha: AppOpacity.x80),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            
            // Warning text
            Text(
              AnalyticsStrings.thisActionCannotBeUndone,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            
            // Action Buttons
            Row(
              children: [
                // Cancel Button
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(AppStrings.no),
                  ),
                ),
                
                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                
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

  void _handleDelete(BuildContext context, WidgetRef ref) {
    // The dialog is gone before the delete ends, so nothing below may touch
    // its context or ref: use the container and the navigator instead.
    final container = ProviderScope.containerOf(context);
    final navigator = Navigator.of(context);
    navigator.pop();
    _deleteSession(container, navigator.context);
  }

  Future<void> _deleteSession(
      ProviderContainer container, BuildContext context) async {
    try {
      final deleteUseCase =
          container.read(deleteMaxPullSessionUsecaseProvider);
      final result = await deleteUseCase.call(
        DeleteMaxPullSessionParams(sessionId: session.id),
      );

      result.fold(
        (failure) {
          // Show error message
          SnackBarService.showError(
            context,
            'Failed to delete session: ${failure.message}',
          );
        },
        (_) {
          // Remove the session from the paginated controller
          container
              .read(paginatedSessionsControllerProvider.notifier)
              .removeSession(session.id);

          SnackBarService.showSuccess(
            context,
            'Session deleted successfully',
          );
          onDeleted?.call();
        },
      );
    } catch (e) {
      // The root navigator's context outlives the dialog.
      SnackBarService.showError(
        // ignore: use_build_context_synchronously
        context,
        'An error occurred: $e',
      );
    }
  }
}