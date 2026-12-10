import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/services/training_stream_watchdog.dart';
import 'device_controller.dart';
import 'training_link_controller.dart';

/// Watches the live training stream for the training controller and reports
/// to [TrainingLinkController]:
/// - a reading out of date ([TrainingStreamWatchdog.staleAfter]) is
///   [TrainingLinkStatus.noData], so pages stop counting from it;
/// - a stream silent for [TrainingStreamWatchdog.silenceLimit] gets its
///   device disconnected, which the link controller then reconnects (or,
///   if the disconnect does not register, shows as lost).
class TrainingStreamMonitor {
  TrainingStreamMonitor({
    required Ref ref,
    required bool Function() isStreaming,
  })  : _ref = ref,
        _isStreaming = isStreaming;

  final Ref _ref;

  /// False while the session has stopped the stream on purpose (paused,
  /// stopping): silence is then expected.
  final bool Function() _isStreaming;

  final TrainingStreamWatchdog _watchdog = TrainingStreamWatchdog();
  Timer? _timer;
  String? _deviceId;

  /// What the link controller was last told: readings live or out of date.
  bool _reportedLive = true;

  /// A packet arrived since [watch]: the link has proved itself again.
  bool _sawData = false;

  TrainingLinkController get _link =>
      _ref.read(trainingLinkControllerProvider.notifier);

  /// Watch the stream that was just (re)started on [deviceId].
  void watch(String deviceId) {
    _deviceId = deviceId;
    _reportedLive = true;
    _sawData = false;
    _watchdog.watch(DateTime.now());
    _timer ??=
        Timer.periodic(TrainingStreamWatchdog.checkInterval, (_) => _check());
  }

  void stop() {
    _watchdog.stop();
    _timer?.cancel();
    _timer = null;
  }

  /// Call for every packet; cheap at 60 Hz.
  void packetArrived() {
    _watchdog.packetArrived(DateTime.now());
    if (!_reportedLive || !_sawData) {
      _reportedLive = true;
      _sawData = true;
      _link.dataArrived();
    }
  }

  void _check() {
    if (!_isStreaming()) return;

    switch (_watchdog.check(DateTime.now())) {
      case TrainingStreamCheck.live:
        return;
      case TrainingStreamCheck.stale:
        if (_reportedLive) {
          _reportedLive = false;
          _link.noData();
        }
      case TrainingStreamCheck.silent:
        final deviceId = _deviceId;
        stop();
        debugPrint('📵 [TrainingStreamMonitor] No data from $deviceId for '
            '${TrainingStreamWatchdog.silenceLimit.inSeconds}s - disconnecting');
        if (deviceId != null) unawaited(_dropDeadStream(deviceId));
    }
  }

  /// Disconnect the device of a dead stream. A disconnect that registers is
  /// seen by the link controller, which reconnects; one that does not leaves
  /// the link waiting for data, so it is told the stream is lost.
  Future<void> _dropDeadStream(String deviceId) async {
    await disconnectUnresponsiveDevice(deviceId);
    _link.streamLost();
  }

  /// Disconnect a device whose stream died, so every page sees the same
  /// disconnect it would see if the device had dropped the link itself.
  ///
  /// Never throws: callers are a timer and a resume that is already
  /// failing. A failed disconnect is shown by the device controller's own
  /// error state.
  Future<void> disconnectUnresponsiveDevice(String deviceId) async {
    final device = _ref
        .read(deviceControllerProvider)
        .connectedDevices
        .where((device) => device.id == deviceId)
        .firstOrNull;
    if (device == null) return; // Already known to be disconnected

    try {
      await _ref
          .read(deviceControllerProvider.notifier)
          .disconnectDevice(device);
    } catch (e) {
      debugPrint(
          '❌ [TrainingStreamMonitor] Failed to disconnect $deviceId: $e');
    }
  }
}
