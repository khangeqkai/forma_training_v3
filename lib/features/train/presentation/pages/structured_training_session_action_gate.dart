import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/snackbar_service.dart';
import '../training_session_strings.dart';
import 'structured_training_session_page.dart';

/// The one owner of "what the live structured session is doing now".
///
/// Rep complete, rest end and skip are step actions: one runs at a time, and
/// a trigger that arrives while one runs is dropped (a rest timer firing
/// during a skip would otherwise move on twice). Ending (Back, the last rep,
/// the pause timeout) runs once: it closes every dialog over the page, lets
/// a running step action finish (so a rep being saved is not saved again as
/// abandoned), stops the device and opens the save page. Both are taken
/// synchronously, before any await. While ending, nothing resumes the
/// session ([sessionEnding]).
mixin StructuredSessionActionGate
    on ConsumerState<StructuredTrainingSessionPage> {
  /// How long ending waits for a running step (a rep being saved).
  static const Duration stepFinishTimeout = Duration(seconds: 10);

  Future<void> stopTrainingMode();
  Future<void> openSavePage();

  /// Saves the rep or rest in progress when the user ends early.
  Future<void> saveStepInProgress();

  /// Stops timers and offers that must not outlive the session.
  void prepareToEnd();

  Future<void>? _stepAction;
  Future<void>? _ending;
  bool _confirmingEnd = false;

  /// "End workout?" is on screen.
  bool endDialogOpen = false;

  bool get sessionEnding => _ending != null;

  /// A rep complete, rest end or skip is under way: readings must not start
  /// timers or finish reps meanwhile.
  bool get stepActionRunning => _stepAction != null;

  /// Runs [action] unless a step action is running or the session is
  /// ending. Returns whether it ran.
  bool runStepAction(Future<void> Function() action) {
    if (_stepAction != null || sessionEnding) return false;
    final done = Completer<void>();
    _stepAction = done.future;
    () async {
      try {
        await action();
      } finally {
        _stepAction = null;
        done.complete();
      }
    }();
    return true;
  }

  /// Ends the session once; later calls get the same end. A failed end is
  /// reported and can be tried again.
  ///
  /// [saveInProgress] saves the step under way (the user ended early).
  /// [beforeSavePage] runs after the device stops, e.g. the timed-out
  /// dialog; it must close itself before the save page replaces this one.
  Future<void> endSession({
    bool saveInProgress = false,
    Future<void> Function()? beforeSavePage,
  }) =>
      _ending ??= _endOrReport(saveInProgress, beforeSavePage);

  Future<void> _endOrReport(
    bool saveInProgress,
    Future<void> Function()? beforeSavePage,
  ) async {
    try {
      await _end(saveInProgress, beforeSavePage);
    } catch (error) {
      _ending = null;
      debugPrint('❌ [StructuredTraining] Ending failed: $error');
      if (mounted) {
        SnackBarService.showError(
            context, TrainingSessionStrings.endFailed(error));
      }
    }
  }

  Future<void> _end(
    bool saveInProgress,
    Future<void> Function()? beforeSavePage,
  ) async {
    closeDialogsOverPage();
    prepareToEnd();
    var stepFinished = true;
    final running = _stepAction;
    if (running != null) {
      stepFinished = await running
          .then((_) => true)
          .timeout(stepFinishTimeout, onTimeout: () => false);
    }
    if (!stepFinished && mounted) {
      // Saving the step as abandoned now could write it twice
      SnackBarService.showWarning(
          context, TrainingSessionStrings.stepStillSaving);
    }
    if (saveInProgress && stepFinished) await saveStepInProgress();
    await stopTrainingMode();
    if (!mounted) return;
    if (beforeSavePage != null) {
      await beforeSavePage();
      if (!mounted) return;
    }
    // The save page replaces the page itself, never a dialog over it
    closeDialogsOverPage();
    await openSavePage();
  }

  /// Closes every route over this page ("End workout?", a resume countdown).
  void closeDialogsOverPage() {
    endDialogOpen = false;
    final page = ModalRoute.of(context);
    if (page == null || page.isCurrent) return;
    Navigator.of(context).popUntil((route) => route == page);
  }

  /// Back and system back ask first; [showDialog] returns whether the user
  /// chose to end. A second Back while asking does nothing.
  Future<void> confirmEnd(Future<bool> Function() showDialog) async {
    if (_confirmingEnd || sessionEnding) return;
    _confirmingEnd = true;
    try {
      final endWorkout = await showDialog();
      if (endWorkout && mounted) await endSession(saveInProgress: true);
    } finally {
      _confirmingEnd = false;
    }
  }
}
