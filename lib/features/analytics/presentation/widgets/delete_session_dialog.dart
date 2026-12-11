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
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Delete Icon
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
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
                size: AppIconSizes.lg,
              ),
            ),
            
            const SizedBox(height: AppSpacing.lg),
            
            // Title
            Text(
              AnalyticsStrings.deleteSession,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: AppSpacing.md),
            
            // Content
            Text(
              AnalyticsStrings.areYouSureYouWantTo,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: AppSpacing.lg),
            
            // Session info container
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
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
                      fontWeight: AppFontWeight.emphasis,
                      color: colorScheme.error,
                    ),
                  ),
                  if (session.deviceName != null) ...[ 
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      AnalyticsStrings.deviceLabel(session.deviceName!),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            
            const SizedBox(height: AppSpacing.md),
            
            // Warning text
            Text(
              AnalyticsStrings.thisActionCannotBeUndone,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.error,
                fontWeight: AppFontWeight.emphasis,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: AppSpacing.lg),
            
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
                
                const SizedBox(width: AppSpacing.md),
                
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
          debugPrint(
              'Max pull delete failed: ${failure.code} ${failure.message}');
          SnackBarService.showError(
            context,
            AnalyticsStrings.deleteSessionFailed,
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
      debugPrint('Max pull delete failed: $e');
      // The root navigator's context outlives the dialog.
      SnackBarService.showError(
        // ignore: use_build_context_synchronously
        context,
        AnalyticsStrings.deleteSessionFailed,
      );
    }
  }
}