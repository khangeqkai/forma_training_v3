import 'package:flutter/material.dart';
import 'discard_confirmation_dialog.dart';
import '../../../../core/widgets/glass_dialog_route.dart';

/// Keeps a finished session's save page from being left by system or browser
/// back without a decision: back asks to discard, and does nothing while a
/// save is running. Leaving otherwise goes through Save or Discard.
class SavePageExitGuard extends StatelessWidget {
  const SavePageExitGuard({
    super.key,
    required this.isSaving,
    required this.onDiscardConfirmed,
    required this.child,
    this.confirmDialog = _defaultDialog,
  });

  static Widget _defaultDialog() => const DiscardConfirmationDialog();

  /// Whether a save is in progress (read when back is pressed).
  final bool Function() isSaving;

  /// Discards the session and leaves the page; the user has already
  /// confirmed.
  final Future<void> Function() onDiscardConfirmed;

  final Widget child;

  /// The question back asks; a page that knows what would be lost names it.
  final Widget Function() confirmDialog;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || isSaving()) return;
        final discard = await showGlassDialog<bool>(
          context: context,
          builder: (_) => confirmDialog(),
        );
        if (discard == true && context.mounted) await onDiscardConfirmed();
      },
      child: child,
    );
  }
}
