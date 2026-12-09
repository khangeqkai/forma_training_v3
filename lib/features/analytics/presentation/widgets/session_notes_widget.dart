import '../analytics_strings.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../../train/presentation/providers/max_pull_session_providers.dart';

class SessionNotesWidget extends ConsumerStatefulWidget {
  final MaxPullSessionEntity session;

  const SessionNotesWidget({
    super.key,
    required this.session,
  });

  @override
  ConsumerState<SessionNotesWidget> createState() => _SessionNotesWidgetState();
}

class _SessionNotesWidgetState extends ConsumerState<SessionNotesWidget> {
  bool _isEditing = false;
  late TextEditingController _notesController;
  bool _isSaving = false;
  MaxPullSessionEntity? _currentSession;

  @override
  void initState() {
    super.initState();
    _currentSession = widget.session;
    _notesController = TextEditingController(text: _currentSession!.notes ?? '');
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch for session updates
    final sessionsAsync = ref.watch(maxPullSessionsProvider);

    // Update current session if the provider has updated data
    sessionsAsync.whenData((sessions) {
      final updatedSession = sessions.where((s) => s.id == widget.session.id).firstOrNull;
      if (updatedSession != null && !_isEditing && mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _currentSession?.notes != updatedSession.notes) {
            setState(() {
              _currentSession = updatedSession;
              _notesController.text = updatedSession.notes ?? '';
            });
          }
        });
      }
    });

    final displaySession = _currentSession ?? widget.session;
    return GlassCard(
borderRadius: AppBorderRadius.lg,
padding: EdgeInsets.all(
              ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
            ),
child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with title and edit button
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AnalyticsStrings.sessionNotes,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (!_isEditing)
                      IconButton(
                        onPressed: () => setState(() => _isEditing = true),
                        icon: Icon(
                          Icons.edit_outlined,
                          color: Theme.of(context).colorScheme.primary,
                          size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
                        ),
                      ),
                  ],
                ),

                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

                // Notes content or input field
                if (_isEditing) ...[
                  TextField(
                    controller: _notesController,
                    maxLines: 4,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Add your notes about this session...',
                      hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x60),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.sm),
                        ),
                        borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x30),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.sm),
                        ),
                        borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x30),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.sm),
                        ),
                        borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      contentPadding: EdgeInsets.all(
                        ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                      ),
                    ),
                  ),
                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

                  // Action buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: _isSaving ? null : _cancelEdit,
                        child: Text(
                          AppStrings.cancel,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x70),
                          ),
                        ),
                      ),
                      SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                      FilledButton(
                        onPressed: _isSaving ? null : _saveNotes,
                        style: FilledButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          foregroundColor: Theme.of(context).colorScheme.onPrimary,
                          padding: EdgeInsets.symmetric(
                            vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                            horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                          ),
                        ),
                        child: _isSaving
                            ? SizedBox(
                                height: AppIconSizes.sm,
                                width: AppIconSizes.sm,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Theme.of(context).colorScheme.onPrimary,
                                  ),
                                ),
                              )
                            : const Text(AppStrings.save),
                      ),
                    ],
                  ),
                ] else ...[
                  // Display notes
                  if (displaySession.notes?.isNotEmpty == true)
                    Text(
                      displaySession.notes!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    )
                  else
                    Text(
                      AnalyticsStrings.noNotesAddedYetTapThe,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x60),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                ],
              ],
            ),
);
  }

  void _cancelEdit() {
    setState(() {
      _isEditing = false;
      _notesController.text = _currentSession?.notes ?? '';
    });
  }

  Future<void> _saveNotes() async {
    if (_isSaving) return;

    setState(() => _isSaving = true);

    try {
      final sessionToUpdate = _currentSession ?? widget.session;
      final updatedSession = sessionToUpdate.copyWith(
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        updatedAt: DateTime.now(),
      );

      final result = await ref
          .read(maxPullSessionRepositoryProvider)
          .updateMaxPullSession(updatedSession);

      result.fold(
        (failure) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AnalyticsStrings.failedToSaveNotes(failure.message)),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        },
        (success) {
          if (mounted) {
            setState(() {
              _isEditing = false;
              _currentSession = updatedSession; // Update local state immediately
            });

            // Refresh the sessions list to show updated notes in other parts of app
            ref.invalidate(maxPullSessionsProvider);

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(AnalyticsStrings.notesSavedSuccessfully),
                backgroundColor: AppColors.metricSustained,
                duration: Duration(seconds: 2),
              ),
            );
          }
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(AnalyticsStrings.anErrorOccurredWhileSavingNotes),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}