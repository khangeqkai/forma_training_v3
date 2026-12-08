import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../../train/presentation/providers/max_pull_session_providers.dart';
import '../../../../core/theme/typography.dart';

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
    return ClipRRect(
      borderRadius: BorderRadius.circular(
        ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.card),
            ),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              width: 0.5,
            ),
          ),
          child: Padding(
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
                        'Session Notes',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: GridTypography.size16 * ResponsiveUtils.responsiveFontScale(context),
                          height: GridTypography.height16,
                        ),
                      ),
                    ),
                    if (!_isEditing)
                      IconButton(
                        onPressed: () => setState(() => _isEditing = true),
                        icon: Icon(
                          Icons.edit_outlined,
                          color: Theme.of(context).colorScheme.primary,
                          size: ResponsiveUtils.responsiveIconSize(context, 20),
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
                      fontSize: GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
                      height: GridTypography.height14,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Add your notes about this session...',
                      hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                        fontSize: GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
                        height: GridTypography.height14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                        ),
                        borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
                        ),
                        borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.small),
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
                          'Cancel',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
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
                                height: 16,
                                width: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Theme.of(context).colorScheme.onPrimary,
                                  ),
                                ),
                              )
                            : const Text('Save'),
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
                        fontSize: GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
                        height: 1.4,
                      ),
                    )
                  else
                    Text(
                      'No notes added yet. Tap the edit button to add notes.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                        fontSize: GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
                        height: GridTypography.height14,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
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
                content: Text('Failed to save notes: ${failure.message}'),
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
                content: Text('Notes saved successfully'),
                backgroundColor: Colors.green,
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
            content: const Text('An error occurred while saving notes'),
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