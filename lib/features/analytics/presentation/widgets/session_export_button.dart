import '../../../../core/theme/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/platform/file_export.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../../train/domain/services/target_load_resolver.dart';
import '../../domain/usecases/build_session_export_usecase.dart';
import '../../domain/entities/session_export_file.dart';
import '../../domain/entities/training_breakdown_analytics_entity.dart';
import '../../domain/entities/training_session_analytics_entity.dart';
import '../../domain/services/export_cancellation.dart';
import '../providers/session_export_providers.dart';
import '../providers/session_target_providers.dart';

/// Exports a saved session, with all its raw force readings, as a CSV file:
/// share sheet on Android/iOS and phone browsers, download on desktops.
class SessionExportButton extends ConsumerStatefulWidget {
  const SessionExportButton.maxPull({
    super.key,
    required MaxPullSessionEntity session,
  })  : _maxPullSession = session,
        _trainingSession = null,
        _trainingReps = const [];

  const SessionExportButton.training({
    super.key,
    required TrainingSessionAnalyticsEntity session,
    required List<TrainingBreakdownAnalyticsEntity> reps,
  })  : _maxPullSession = null,
        _trainingSession = session,
        _trainingReps = reps;

  final MaxPullSessionEntity? _maxPullSession;
  final TrainingSessionAnalyticsEntity? _trainingSession;
  final List<TrainingBreakdownAnalyticsEntity> _trainingReps;

  @override
  ConsumerState<SessionExportButton> createState() =>
      _SessionExportButtonState();
}

class _SessionExportButtonState extends ConsumerState<SessionExportButton> {
  /// The build the running export is waiting on; null when idle.
  Future<SessionExportFile>? _exporting;
  ExportCancellation? _exportingCancellation;

  bool get _busy => _exporting != null;

  /// The file for the session currently shown, built or still building.
  ///
  /// Replaced (never completed into) when the session changes, so a build
  /// that finishes after a switch cannot be handed out for the new session.
  /// Kept after a share so a second tap hands the file over at once.
  Future<SessionExportFile>? _file;
  ExportCancellation? _fileCancellation;

  @override
  void initState() {
    super.initState();
    _prepareForBrowser();
  }

  @override
  void didUpdateWidget(covariant SessionExportButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_sessionId(oldWidget) != _sessionId(widget)) {
      // Another session: an export still running for the old one is
      // stopped and shows nothing (see [_export]), and the button is free
      // for the new one.
      _exportingCancellation?.cancel();
      _exporting = null;
      _exportingCancellation = null;
      _dropFile();
      _prepareForBrowser();
    } else if (!identical(oldWidget._maxPullSession, widget._maxPullSession) ||
        !identical(oldWidget._trainingSession, widget._trainingSession) ||
        !identical(oldWidget._trainingReps, widget._trainingReps)) {
      // The same session, reloaded (e.g. after a note edit). The next export
      // uses the new data; one already running finishes with what was
      // tapped, and the new file is prepared once it is done.
      // Identity, not ==: Freezed equality would compare the force blobs
      // byte by byte on every rebuild.
      _dropFile();
      if (!_busy) _prepareForBrowser();
    }
  }

  @override
  void dispose() {
    _exportingCancellation?.cancel();
    _fileCancellation?.cancel();
    super.dispose();
  }

  /// Forgets the prepared file, stopping its build unless the running
  /// export is waiting on it.
  void _dropFile() {
    if (!identical(_file, _exporting)) _fileCancellation?.cancel();
    _file = null;
    _fileCancellation = null;
  }

  /// Browsers open the share sheet only shortly after a tap, so on web the
  /// file is built as soon as the session is shown, leaving the tap with
  /// nothing to do but share. Native share sheets have no such limit.
  void _prepareForBrowser() {
    if (!kIsWeb) return;
    // The error, if any, is reported when the user taps export.
    _startBuild().then((_) {}, onError: (Object _) {});
  }

  static String _sessionId(SessionExportButton button) =>
      button._maxPullSession?.id ?? button._trainingSession!.id;

  Future<SessionExportFile> _startBuild() {
    _fileCancellation?.cancel();
    final cancellation = ExportCancellation();
    final usecase = ref.read(buildSessionExportUsecaseProvider);
    final maxPull = widget._maxPullSession;
    final build = maxPull != null
        ? usecase.maxPull(maxPull, cancellation: cancellation)
        : _buildTraining(usecase, cancellation);
    _file = build;
    _fileCancellation = cancellation;
    return build;
  }

  /// Works out the maxes the plan's percent targets are of (the screens use
  /// the same provider), so the file carries the target in kg.
  Future<SessionExportFile> _buildTraining(
    BuildSessionExportUseCase usecase,
    ExportCancellation cancellation,
  ) async {
    final session = widget._trainingSession!;
    final reps = widget._trainingReps;
    HandMaxes? maxes;
    String? unavailable;
    try {
      maxes = await ref.read(sessionTargetMaxesProvider(session).future);
    } catch (error) {
      unavailable = error is Failure ? error.message : '$error';
    }
    cancellation.check();
    return usecase.training(session, reps,
        maxes: maxes,
        maxesUnavailableReason: unavailable,
        cancellation: cancellation);
  }

  Rect? _shareOrigin() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> _export() async {
    if (_busy) return;
    final origin = _shareOrigin();
    final pending = _file ?? _startBuild();
    // Block body: an arrow would hand the assigned Future back to setState.
    setState(() {
      _exporting = pending;
      _exportingCancellation = _fileCancellation;
    });
    var buildFailed = false;
    // Each `!mounted || !identical(_exporting, pending)` below asks whether
    // this export still belongs to the session on screen. Once the user has
    // moved to another one, its result is not shown.
    try {
      final SessionExportFile file;
      try {
        file = await pending;
      } catch (_) {
        // A failed build is not kept: the next tap tries again.
        buildFailed = true;
        if (identical(_file, pending)) {
          _file = null;
          _fileCancellation = null;
        }
        if (!mounted || !identical(_exporting, pending)) return;
        rethrow;
      }
      if (!mounted || !identical(_exporting, pending)) return;
      final outcome = await ref.read(fileDelivererProvider)(
        fileName: file.fileName,
        mimeType: file.mimeType,
        bytes: file.bytes,
        sharePositionOrigin: origin,
      );
      if (!mounted || !identical(_exporting, pending)) return;
      if (outcome == FileExportOutcome.downloaded) {
        SnackBarService.showSuccess(
            context, 'Saved ${file.fileName} to your downloads');
      }
    } catch (error) {
      if (!mounted || !identical(_exporting, pending)) return;
      SnackBarService.showError(context, 'Export failed. ${_describe(error)}');
    } finally {
      if (mounted && identical(_exporting, pending)) {
        setState(() {
          _exporting = null;
          _exportingCancellation = null;
        });
        // The session was reloaded while this export ran: prepare the file
        // from the new data now.
        if (_file == null && !buildFailed) _prepareForBrowser();
      }
    }
  }

  /// The messages of the errors this feature raises itself are written for
  /// the user; anything else (a platform or plugin failure) is not, so it
  /// goes to the log and the user gets a plain retry hint.
  static String _describe(Object error) {
    switch (error) {
      case FormatException(:final message):
        return message;
      case StateError(:final message):
        return message;
      default:
        debugPrint('Session export failed: $error');
        return 'Please try again.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final iconSize =
        ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md);

    return IconButton(
      tooltip: 'Export session data',
      onPressed: _busy ? null : _export,
      icon: _busy
          ? SizedBox.square(
              dimension: iconSize,
              child: CircularProgressIndicator(color: color),
            )
          : Icon(Icons.ios_share, size: iconSize, color: color),
    );
  }
}
