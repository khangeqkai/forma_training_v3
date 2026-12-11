import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/ble_device_entity.dart';
import '../../domain/entities/device_connection_state.dart';
import '../../core/ble_constants.dart';
import 'device_controller.dart';

part 'training_link_controller.g.dart';

/// How the link to the training device stands during a session.
enum TrainingLinkStatus {
  /// No session is using a device.
  idle,

  /// Readings are arriving.
  live,

  /// The device is connected but no reading came for a moment; the number
  /// on screen is out of date and nothing is counted from it.
  noData,

  /// The device dropped and the app is connecting to it again.
  reconnecting,

  /// The device is gone and reconnecting did not work: the user must act.
  lost,
}

@immutable
class TrainingLinkState {
  const TrainingLinkState({
    this.status = TrainingLinkStatus.idle,
    this.screenMayLock = false,
  });

  final TrainingLinkStatus status;

  /// The screen could not be kept on, so it may lock and pause the session.
  /// Shown until the user dismisses it.
  final bool screenMayLock;

  /// The user has to know about the link (reading out of date, or device
  /// gone).
  bool get hasProblem =>
      status == TrainingLinkStatus.noData ||
      status == TrainingLinkStatus.reconnecting ||
      status == TrainingLinkStatus.lost;

  TrainingLinkState copyWith({
    TrainingLinkStatus? status,
    bool? screenMayLock,
  }) =>
      TrainingLinkState(
        status: status ?? this.status,
        screenMayLock: screenMayLock ?? this.screenMayLock,
      );

  @override
  bool operator ==(Object other) =>
      other is TrainingLinkState &&
      other.status == status &&
      other.screenMayLock == screenMayLock;

  @override
  int get hashCode => Object.hash(status, screenMayLock);
}

/// Keeps the device of a running session connected.
///
/// When the device drops (or the training controller drops it because it
/// stopped sending data), the device is reconnected once automatically,
/// without the browser's device list. If that fails the status is
/// [TrainingLinkStatus.lost] and the session pages offer [reconnect]. The
/// pages resume their session when the device is back.
@Riverpod(keepAlive: true)
class TrainingLinkController extends _$TrainingLinkController {
  BleDeviceEntity? _device;

  /// The automatic reconnect was spent on the current drop; it is refunded
  /// once readings arrive again, so a device that keeps failing does not
  /// reconnect in a loop.
  bool _autoReconnectUsed = false;
  bool _screenHintDismissed = false;

  @override
  TrainingLinkState build() {
    ref.listen<DeviceConnectionState>(
        deviceControllerProvider, _onDevicesChanged);
    return const TrainingLinkState();
  }

  /// A session started streaming from [deviceId].
  ///
  /// Throws if the device is not connected: a session cannot stream from it.
  void watch(String deviceId) {
    final device = ref
        .read(deviceControllerProvider)
        .connectedDevices
        .where((device) => device.id == deviceId)
        .firstOrNull;
    if (device == null) {
      throw StateError('Training device $deviceId is not connected');
    }
    _device = device;
    _autoReconnectUsed = false;
    state = state.copyWith(status: TrainingLinkStatus.live);
  }

  /// Whether [deviceId] is already in a session's care (e.g. a playground
  /// restarting after its device came back).
  bool isWatching(String deviceId) => _device?.id == deviceId;

  /// The device the running session streams from, from its start until it
  /// ends (kept through pauses and drops). Pages pause, resume and detect a
  /// lost device by this id, never by whichever device is listed first.
  String? get sessionDeviceId => _device?.id;

  /// The session ended; a later drop is none of the session's business.
  void release() {
    _device = null;
    // The next session reports its own screen lock
    state = const TrainingLinkState();
  }

  /// Readings are arriving.
  void dataArrived() {
    if (_device == null) return;
    _autoReconnectUsed = false;
    state = state.copyWith(status: TrainingLinkStatus.live);
  }

  /// No reading for a moment while the device is still connected.
  void noData() {
    if (state.status != TrainingLinkStatus.live) return;
    state = state.copyWith(status: TrainingLinkStatus.noData);
  }

  /// The stream died but dropping the device did not register as a drop
  /// (the disconnect failed, or the device was not listed as connected):
  /// let the user act instead of waiting for data that will not come.
  void streamLost() {
    if (_device == null) return;
    if (state.status == TrainingLinkStatus.live ||
        state.status == TrainingLinkStatus.noData) {
      debugPrint(
          '🔗 [TrainingLink] Stream lost without a drop - asking the user');
      state = state.copyWith(status: TrainingLinkStatus.lost);
    }
  }

  /// Connect to the session's device again, without the device list.
  Future<void> reconnect() async {
    final device = _device;
    if (device == null) {
      throw StateError('No training session is using a device');
    }
    if (state.status == TrainingLinkStatus.reconnecting) return;
    await _connect(device);
  }

  /// Whether the screen could be kept on for this session.
  void reportScreenKeptOn(bool keptOn) {
    state = state.copyWith(screenMayLock: !keptOn && !_screenHintDismissed);
  }

  /// The user has read the screen hint; it is not shown again this run.
  void dismissScreenHint() {
    _screenHintDismissed = true;
    state = state.copyWith(screenMayLock: false);
  }

  void _onDevicesChanged(
      DeviceConnectionState? previous, DeviceConnectionState next) {
    final device = _device;
    if (device == null) return;

    final isConnected = next.connectedDevices.any((d) => d.id == device.id);
    final wasConnected =
        previous?.connectedDevices.any((d) => d.id == device.id) ?? false;
    final status = state.status;

    // Back means listed again after being gone. A silent device that is
    // still listed while [_connect] drops it (the controller says it is
    // disconnecting) has not come back.
    if (isConnected &&
        !wasConnected &&
        (status == TrainingLinkStatus.reconnecting ||
            status == TrainingLinkStatus.lost)) {
      debugPrint('🔗 [TrainingLink] ${device.name} is back');
      state = state.copyWith(status: TrainingLinkStatus.live);
      return;
    }

    final dropped = !isConnected &&
        (status == TrainingLinkStatus.live ||
            status == TrainingLinkStatus.noData);
    if (!dropped) return;

    if (_autoReconnectUsed) {
      debugPrint(
          '🔗 [TrainingLink] ${device.name} dropped again - asking the user');
      state = state.copyWith(status: TrainingLinkStatus.lost);
      return;
    }

    debugPrint('🔗 [TrainingLink] ${device.name} dropped - reconnecting');
    _autoReconnectUsed = true;
    state = state.copyWith(status: TrainingLinkStatus.reconnecting);
    // Not inside the device controller's own notification
    Future(() => _connect(device));
  }

  /// Never leaves the status at [TrainingLinkStatus.reconnecting]: it ends
  /// live (the listener sees the device back) or [TrainingLinkStatus.lost].
  /// Does nothing once the session has let go of [device]: a reconnect
  /// scheduled before [release] must not connect it again.
  ///
  /// A device whose stream died while it is still listed as connected (see
  /// [streamLost]) is disconnected first. Connecting a listed device changes
  /// nothing the pages or this controller can see, so the session would
  /// neither pause nor resume; dropped and connected again, it does both.
  Future<void> _connect(BleDeviceEntity device) async {
    if (!_isSessionDevice(device)) return;
    state = state.copyWith(status: TrainingLinkStatus.reconnecting);
    final devices = ref.read(deviceControllerProvider.notifier);
    try {
      await _deviceControllerSettled();
      if (!_isSessionDevice(device)) return;
      if (_isListed(device)) {
        debugPrint('🔗 [TrainingLink] ${device.name} is listed but silent - '
            'dropping it before connecting');
        await devices.disconnectDevice(device);
        if (!_isSessionDevice(device)) return;
        if (_isListed(device)) {
          throw StateError('${device.name} did not disconnect');
        }
      }
      await devices.connectToDevice(device);
    } catch (e) {
      debugPrint('🔗 [TrainingLink] Reconnecting to ${device.name} threw: $e');
    }

    // Released, or another session took over meanwhile
    if (!_isSessionDevice(device)) return;

    // A device that came back has already made the status live (the
    // listener saw it listed again); a later connection still does
    if (state.status == TrainingLinkStatus.reconnecting) {
      debugPrint('🔗 [TrainingLink] Reconnecting to ${device.name} failed');
      state = state.copyWith(status: TrainingLinkStatus.lost);
    }
  }

  bool _isSessionDevice(BleDeviceEntity device) => _device?.id == device.id;

  bool _isListed(BleDeviceEntity device) => ref
      .read(deviceControllerProvider)
      .connectedDevices
      .any((d) => d.id == device.id);

  /// Wait until the device controller is not in the middle of connecting or
  /// disconnecting: a reconnect started while the old link is still closing
  /// fails. Gives up after [BleConstants.connectionTimeout]; the connect
  /// attempt that follows then fails and the status becomes lost.
  Future<void> _deviceControllerSettled() {
    bool busy(DeviceConnectionState s) =>
        s.connectionStep == BleConnectionStep.connecting ||
        s.connectionStep == BleConnectionStep.disconnecting;

    if (!busy(ref.read(deviceControllerProvider))) return Future.value();

    final settled = Completer<void>();
    late final ProviderSubscription<DeviceConnectionState> subscription;
    subscription = ref.listen<DeviceConnectionState>(
      deviceControllerProvider,
      (_, next) {
        if (!busy(next) && !settled.isCompleted) {
          subscription.close();
          settled.complete();
        }
      },
    );
    return settled.future.timeout(
      BleConstants.connectionTimeout,
      onTimeout: subscription.close,
    );
  }
}
