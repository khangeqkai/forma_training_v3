import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../../train/domain/usecases/delete_max_pull_session_usecase.dart';
import '../../../train/presentation/providers/max_pull_session_providers.dart';
import '../controllers/paginated_sessions_controller.dart';
import '../services/session_display_service.dart';

class DeleteSessionDialog extends ConsumerWidget {
  final MaxPullSessionEntity session;

  const DeleteSessionDialog({
    super.key,
    required this.session,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionDisplayService = SessionDisplayService();
    final colorScheme = Theme.of(context).colorScheme;
    
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
            child: Container(
              constraints: BoxConstraints(
                maxWidth: 450,
                minHeight: 200,
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colorScheme.primaryContainer.withValues(alpha: 0.9),
                    colorScheme.secondary.withValues(alpha: 0.9),
                  ],
                ),
                borderRadius: BorderRadius.circular(25),
                border: GradientBoxBorder(
                  gradient: LinearGradient(
                    colors: [
                      colorScheme.primary.withValues(alpha: 0.5),
                      colorScheme.secondaryContainer.withValues(alpha: 0.5),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  width: 2,
                ),
              ),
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
                            colorScheme.errorContainer.withValues(alpha: 0.3),
                            colorScheme.error.withValues(alpha: 0.2),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.delete_outline,
                        color: colorScheme.error,
                        size: ResponsiveUtils.responsiveIconSize(context, 32),
                      ),
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                    
                    // Title
                    Text(
                      'Delete Session',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: (Theme.of(context).textTheme.headlineSmall?.fontSize ?? 20) *
                            ResponsiveUtils.responsiveFontScale(context),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                    
                    // Content
                    Text(
                      'Are you sure you want to delete this session?',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.8),
                        fontSize: (Theme.of(context).textTheme.bodyMedium?.fontSize ?? 14) *
                            ResponsiveUtils.responsiveFontScale(context),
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
                            colorScheme.error.withValues(alpha: 0.05),
                            colorScheme.errorContainer.withValues(alpha: 0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: colorScheme.error.withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Max Pull - ${sessionDisplayService.formatDate(session.createdAt)}',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.error,
                              fontSize: (Theme.of(context).textTheme.bodyMedium?.fontSize ?? 14) *
                                  ResponsiveUtils.responsiveFontScale(context),
                            ),
                          ),
                          if (session.deviceName != null) ...[ 
                            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                            Text(
                              'Device: ${session.deviceName}',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: colorScheme.error.withValues(alpha: 0.8),
                                fontSize: (Theme.of(context).textTheme.bodySmall?.fontSize ?? 12) *
                                    ResponsiveUtils.responsiveFontScale(context),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                    
                    // Warning text
                    Text(
                      'This action cannot be undone.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.error,
                        fontWeight: FontWeight.w600,
                        fontSize: (Theme.of(context).textTheme.bodySmall?.fontSize ?? 12) *
                            ResponsiveUtils.responsiveFontScale(context),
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
                            child: const Text('No'),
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
                            child: const Text('Delete'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleDelete(BuildContext context, WidgetRef ref) {
    Navigator.of(context).pop();
    _deleteSession(context, ref);
  }

  Future<void> _deleteSession(BuildContext context, WidgetRef ref) async {
    try {
      final deleteUseCase = ref.read(deleteMaxPullSessionUsecaseProvider);
      final result = await deleteUseCase.call(
        DeleteMaxPullSessionParams(sessionId: session.id),
      );
      
      if (!context.mounted) return;
      
      result.fold(
        (failure) {
          // Show error message
          SnackBarService.showError(
            context,
            'Failed to delete session: ${failure.message}',
          );
        },
        (_) {
          // Show success message
          SnackBarService.showSuccess(
            context,
            'Session deleted successfully',
          );
          
          // Remove the session from the paginated controller
          ref.read(paginatedSessionsControllerProvider.notifier).removeSession(session.id);
        },
      );
    } catch (e) {
      if (!context.mounted) return;
      
      if (context.mounted) {
        SnackBarService.showError(
          context,
          'An error occurred: $e',
        );
      }
    }
  }
}