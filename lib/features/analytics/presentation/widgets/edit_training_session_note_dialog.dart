import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/services/snackbar_service.dart';
import '../providers/training_session_update_note_provider.dart';

/// Dialog to edit training session note
class EditTrainingSessionNoteDialog extends ConsumerStatefulWidget {
  final String sessionId;
  final String? currentNote;

  const EditTrainingSessionNoteDialog({
    super.key,
    required this.sessionId,
    required this.currentNote,
  });

  @override
  ConsumerState<EditTrainingSessionNoteDialog> createState() =>
      _EditTrainingSessionNoteDialogState();
}

class _EditTrainingSessionNoteDialogState
    extends ConsumerState<EditTrainingSessionNoteDialog> {
  late TextEditingController _noteController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.currentNote ?? '');
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    setState(() {
      _isSaving = true;
    });

    try {
      await ref.read(
        updateTrainingSessionNoteProvider(
          sessionId: widget.sessionId,
          note: _noteController.text.trim(),
        ).future,
      );

      if (mounted) {
        Navigator.of(context).pop(true); // Return true to indicate success
        SnackBarService.showSuccess(context, 'Note updated successfully');
      }
    } catch (e) {
      if (mounted) {
        SnackBarService.showError(context, 'Failed to update note: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                maxWidth: 420,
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
                padding: EdgeInsets.all(
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icon
                    Container(
                      padding: EdgeInsets.all(
                        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colorScheme.primary.withValues(alpha: 0.2),
                            colorScheme.secondaryContainer.withValues(alpha: 0.2),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.edit_note,
                        color: colorScheme.primary,
                        size: ResponsiveUtils.responsiveIconSize(context, 32),
                      ),
                    ),

                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

                    // Title
                    Text(
                      'Edit Note',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                            fontSize: (Theme.of(context).textTheme.headlineSmall?.fontSize ?? 20) *
                                ResponsiveUtils.responsiveFontScale(context),
                          ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

                    // Note text field
                    TextField(
                      controller: _noteController,
                      maxLines: 5,
                      maxLength: 500,
                      enabled: !_isSaving,
                      decoration: InputDecoration(
                        hintText: 'Add a note about this training session...',
                        border: const OutlineInputBorder(),
                        filled: true,
                        fillColor: colorScheme.surface.withValues(alpha: 0.5),
                      ),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface,
                          ),
                    ),

                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

                    // Action buttons
                    Row(
                      children: [
                        // Cancel button
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
                            child: const Text('Cancel'),
                          ),
                        ),

                        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

                        // Save button
                        Expanded(
                          child: FilledButton(
                            onPressed: _isSaving ? null : _handleSave,
                            child: _isSaving
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Text('Save'),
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
}
