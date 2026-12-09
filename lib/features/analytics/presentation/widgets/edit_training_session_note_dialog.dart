import '../analytics_strings.dart';
import '../../../../core/constants/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/snackbar_service.dart';
import '../providers/training_session_update_note_provider.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../../../../core/theme/app_theme.dart';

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
  static const double _dialogMaxWidth = 416;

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

    return GlassDialog(
      maxWidth: _dialogMaxWidth,
      maxHeight: MediaQuery.of(context).size.height * 0.8,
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
                    colorScheme.primary.withValues(alpha: AppOpacity.x20),
                    AppColors.accent.withValues(alpha: AppOpacity.x20),
                  ],
                ),
                borderRadius: BorderRadius.circular(AppBorderRadius.lg),
              ),
              child: Icon(
                Icons.edit_note,
                color: colorScheme.primary,
                size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
              ),
            ),

            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

            // Title
            Text(
              AnalyticsStrings.editNote,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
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
                fillColor: colorScheme.surface.withValues(alpha: AppOpacity.x50),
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
                    child: const Text(AppStrings.cancel),
                  ),
                ),

                SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),

                // Save button
                Expanded(
                  child: FilledButton(
                    onPressed: _isSaving ? null : _handleSave,
                    child: _isSaving
                        ? const SizedBox(
                            width: AppIconSizes.sm,
                            height: AppIconSizes.sm,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(AppStrings.save),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
