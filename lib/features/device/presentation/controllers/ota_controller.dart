import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';

import '../../domain/entities/firmware_entity.dart';
import '../../domain/entities/ota_session_entity.dart';
import '../../domain/entities/ota_status_entity.dart';
import '../../domain/services/crc32_service.dart';
import '../providers/ota_providers.dart';

part 'ota_controller.freezed.dart';
part 'ota_controller.g.dart';

@freezed
class OtaControllerState with _$OtaControllerState {
  const factory OtaControllerState({
    @Default([]) List<FirmwareEntity> availableFirmware,
    @Default(false) bool isLoadingFirmware,
    @Default(false) bool isDownloadingFirmware,
    @Default(false) bool isOtaInProgress,
    FirmwareEntity? selectedFirmware,
    OtaSessionEntity? currentSession,
    OtaStatusEntity? currentStatus,
    Uint8List? downloadedFirmwareData,
    String? error,
    @Default(false) bool showProgress,
  }) = _OtaControllerState;

  const OtaControllerState._();

  bool get canStartOta => 
      selectedFirmware != null && 
      downloadedFirmwareData != null && 
      !isOtaInProgress;

  bool get hasError => error != null;
  
  double get progressPercentage {
    return currentStatus?.progressPercentage.toDouble() ?? 0.0;
  }

  String get statusMessage => 
      currentStatus?.statusMessage ?? 'Ready';
}

@Riverpod(keepAlive: true)
class OtaController extends _$OtaController {
  StreamSubscription<Either<Failure, OtaStatusEntity>>? _statusSubscription;
  Timer? _progressTimer;
  int _firmwareRequest = 0;

  @override
  OtaControllerState build() {
    ref.onDispose(() {
      dispose();
    });

    return const OtaControllerState();
  }

  /// Load available firmware from remote storage
  Future<void> loadAvailableFirmware({
    required String currentVersion,
    String? hardwareVersion,
    bool stableOnly = true,
  }) async {
    // A newer request (another device version) supersedes one still running
    final request = ++_firmwareRequest;

    state = state.copyWith(
      isLoadingFirmware: true,
      availableFirmware: [],
      error: null,
    );

    try {
      final useCase = ref.read(checkFirmwareUpdatesUseCaseProvider);
      final result = await useCase(
        currentVersion: currentVersion,
        hardwareVersion: hardwareVersion,
        stableOnly: stableOnly,
      );
      if (request != _firmwareRequest) return;

      result.fold(
        (failure) {
          state = state.copyWith(
            isLoadingFirmware: false,
            error: failure.message,
          );
        },
        (firmware) {
          state = state.copyWith(
            isLoadingFirmware: false,
            availableFirmware: firmware,
            error: null,
          );
        },
      );
    } catch (e) {
      if (request != _firmwareRequest) return;
      state = state.copyWith(
        isLoadingFirmware: false,
        error: 'Failed to load firmware: $e',
      );
    }
  }

  /// Select firmware for OTA update
  void selectFirmware(FirmwareEntity firmware) {
    state = state.copyWith(
      selectedFirmware: firmware,
      downloadedFirmwareData: null, // Reset downloaded data
      error: null,
    );
  }

  /// Download selected firmware
  Future<void> downloadSelectedFirmware() async {
    final firmware = state.selectedFirmware;
    if (firmware == null || state.isDownloadingFirmware) return;

    state = state.copyWith(
      isDownloadingFirmware: true,
      error: null,
    );

    try {
      final useCase = ref.read(downloadFirmwareUseCaseProvider);
      final result = await useCase(firmware);

      result.fold(
        (failure) {
          state = state.copyWith(
            isDownloadingFirmware: false,
            error: failure.message,
          );
        },
        (firmwareData) {
          // Compute CRC32 for the downloaded firmware
          final crc32 = Crc32Service.calculateCrc32(firmwareData);
          final crc32Hex = Crc32Service.crc32ToHex(crc32);
          
          // Update firmware entity with actual file size and computed CRC32
          final updatedFirmware = firmware.copyWith(
            fileSize: firmwareData.length,
            crc32Checksum: crc32Hex,
          );
          
          state = state.copyWith(
            isDownloadingFirmware: false,
            downloadedFirmwareData: firmwareData,
            selectedFirmware: updatedFirmware,
            error: null,
          );
        },
      );
    } catch (e) {
      state = state.copyWith(
        isDownloadingFirmware: false,
        error: 'Failed to download firmware: $e',
      );
    }
  }

  /// Start OTA update process
  Future<void> startOtaUpdate(BluetoothDevice device) async {
    final firmware = state.selectedFirmware;
    final firmwareData = state.downloadedFirmwareData;
    
    if (firmware == null || firmwareData == null || state.isOtaInProgress) {
      return;
    }

    state = state.copyWith(
      isOtaInProgress: true,
      showProgress: true,
      error: null,
      currentSession: OtaSessionEntity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        deviceId: device.platformName,
        firmware: firmware,
        state: const OtaSessionState.initialized(),
        startedAt: DateTime.now(),
        totalBytes: firmware.fileSize,
        currentPhase: 'Initializing',
      ),
    );

    try {
      final useCase = ref.read(startOtaUpdateUseCaseProvider);
      final result = await useCase(
        device: device,
        firmware: firmware,
        firmwareData: firmwareData,
      );

      result.fold(
        (failure) {
          state = state.copyWith(
            isOtaInProgress: false,
            showProgress: false,
            error: failure.message,
            currentSession: state.currentSession?.copyWith(
              state: const OtaSessionState.failed(),
              completedAt: DateTime.now(),
            ),
          );
        },
        (_) {
          // Success - OTA service is now initialized, start monitoring
          _startProgressMonitoring();
          
          // Also try to get the current status immediately to avoid missing initial updates
          _getCurrentStatusOnce();
        },
      );
    } catch (e) {
      _stopProgressMonitoring();
      state = state.copyWith(
        isOtaInProgress: false,
        showProgress: false,
        error: 'Failed to start OTA update: $e',
        currentSession: state.currentSession?.copyWith(
          state: const OtaSessionState.failed(),
          completedAt: DateTime.now(),
        ),
      );
    }
  }

  /// Abort ongoing OTA update
  Future<void> abortOtaUpdate() async {
    if (!state.isOtaInProgress) return;

    try {
      final useCase = ref.read(abortOtaUpdateUseCaseProvider);
      final result = await useCase();

      result.fold(
        (failure) => _failAbort(failure.message),
        (_) {
          _stopProgressMonitoring();
          state = state.copyWith(
            isOtaInProgress: false,
            showProgress: false,
            currentSession: state.currentSession?.copyWith(
              state: const OtaSessionState.aborted(),
              completedAt: DateTime.now(),
            ),
          );
        },
      );
    } catch (e) {
      _failAbort('$e');
    }
  }

  /// The device was not told to stop: show a failure, never "cancelled", and
  /// let the dialog close.
  void _failAbort(String reason) {
    _stopProgressMonitoring();
    final message = 'Failed to cancel the update: $reason';
    state = state.copyWith(
      isOtaInProgress: false,
      error: message,
      currentSession: state.currentSession?.copyWith(
        state: const OtaSessionState.failed(),
        currentPhase: message,
        completedAt: DateTime.now(),
      ),
    );
  }

  /// Close the progress dialog after the update finished (done, failed or
  /// cancelled): drops the finished session and its error so the firmware
  /// list shows again.
  void dismissFinishedSession() {
    if (state.isOtaInProgress) return;
    _stopProgressMonitoring();
    state = state.copyWith(
      showProgress: false,
      currentSession: null,
      currentStatus: null,
      error: null,
    );
  }

  /// Clear error state
  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Hide progress dialog
  void hideProgress() {
    state = state.copyWith(showProgress: false);
  }

  /// Reset OTA state
  void resetOtaState() {
    _stopProgressMonitoring();
    state = state.copyWith(
      selectedFirmware: null,
      downloadedFirmwareData: null,
      currentSession: null,
      currentStatus: null,
      isOtaInProgress: false,
      showProgress: false,
      error: null,
    );
  }

  // Private methods

  void _startProgressMonitoring() {
    _stopProgressMonitoring(); // Ensure no duplicate subscriptions
    
    // Monitor OTA status stream
    final monitorUseCase = ref.read(monitorOtaProgressUseCaseProvider);
    final stream = monitorUseCase();
    _statusSubscription = stream.listen(
      (statusResult) {
        statusResult.fold(
          (failure) => _failOta(failure.message),
          _updateOtaStatus,
        );
      },
      onError: (Object error) => _failOta('OTA monitoring error: $error'),
    );

    // Start periodic progress updates
    _progressTimer = Timer.periodic(
      const Duration(milliseconds: 500),
      (_) => _updateProgressInfo(),
    );
  }

  void _stopProgressMonitoring() {
    _statusSubscription?.cancel();
    _statusSubscription = null;
    _progressTimer?.cancel();
    _progressTimer = null;
  }

  void _updateOtaStatus(OtaStatusEntity status) {
    state = state.copyWith(currentStatus: status);

    // Update session state based on OTA status
    if (state.currentSession != null) {
      OtaSessionState sessionState;
      String currentPhase;

      if (status.isActive) {
        if (status.progressPercentage >= 100) {
          // Phase 4: Verification phase - wait for 0x02 SUCCESS status
          sessionState = const OtaSessionState.transferring();
          currentPhase = 'Verifying firmware...';
        } else {
          // Phase 3: Data transfer in progress
          sessionState = const OtaSessionState.transferring();
          currentPhase = 'Transferring firmware (${status.progressPercentage}%)';
        }
      } else if (status.isSuccess) {
        // Phase 5: SUCCESS (0x02) received - firmware upgrade completed!
        sessionState = const OtaSessionState.completed();
        currentPhase = 'Firmware upgrade successful!';
        _handleOtaCompletion(true);
      } else if (status.isError) {
        sessionState = const OtaSessionState.failed();
        currentPhase = 'Update failed: ${status.statusCode.displayName}';
        _handleOtaCompletion(false);
      } else {
        sessionState = const OtaSessionState.initialized();
        currentPhase = 'Preparing for update';
      }

      state = state.copyWith(
        currentSession: state.currentSession!.copyWith(
          state: sessionState,
          progressPercentage: status.progressPercentage,
          currentPhase: currentPhase,
        ),
      );
    }
  }

  void _updateProgressInfo() {
    final session = state.currentSession;
    if (session == null || !session.isActive) return;

    // Calculate transfer rate and estimated time remaining
    final elapsed = DateTime.now().difference(session.startedAt);
    final bytesTransferred = (session.progressPercentage / 100 * session.totalBytes).round();
    final transferRate = elapsed.inMilliseconds > 0 
        ? bytesTransferred / (elapsed.inMilliseconds / 1000)
        : 0.0;

    Duration? estimatedTimeRemaining;
    if (transferRate > 0 && session.progressPercentage > 0) {
      final remainingBytes = session.totalBytes - bytesTransferred;
      final remainingSeconds = remainingBytes / transferRate;
      estimatedTimeRemaining = Duration(seconds: remainingSeconds.round());
    }

    state = state.copyWith(
      currentSession: session.copyWith(
        bytesTransferred: bytesTransferred,
        transferRate: transferRate,
        estimatedTimeRemaining: estimatedTimeRemaining,
      ),
    );
  }

  /// The host side of the update failed (the device never said so): end
  /// the update as failed, so the progress dialog shows why and can close.
  void _failOta(String message) {
    _stopProgressMonitoring();
    _abortDeviceSession();
    state = state.copyWith(
      isOtaInProgress: false,
      error: message,
      currentSession: state.currentSession?.copyWith(
        state: const OtaSessionState.failed(),
        currentPhase: 'Update failed: $message',
        completedAt: DateTime.now(),
      ),
    );
  }

  /// Ends the device's update session after a host-side failure, so a retry
  /// can't meet a leftover ACTIVE session. Best effort: the link may be the
  /// thing that failed, and the failure shown is the original one.
  void _abortDeviceSession() {
    try {
      ref.read(abortOtaUpdateUseCaseProvider)().then<void>((_) {}, onError: (Object _) {});
    } catch (_) {
      // No OTA service to abort on
    }
  }

  void _handleOtaCompletion(bool success) {
    _stopProgressMonitoring();
    
    state = state.copyWith(
      isOtaInProgress: false,
      currentSession: state.currentSession?.copyWith(
        completedAt: DateTime.now(),
      ),
    );

    if (success) {
      // Auto-close dialog after showing success briefly (device will restart)
      Timer(const Duration(seconds: 3), () {
        if (state.showProgress) {
          state = state.copyWith(showProgress: false);
        }
      });
    } else if (state.currentStatus != null) {
      state = state.copyWith(
        error: state.currentStatus!.statusCode.errorDescription,
      );
    }
  }


  void _getCurrentStatusOnce() async {
    try {
      final monitorUseCase = ref.read(monitorOtaProgressUseCaseProvider);
      final currentStatusResult = await monitorUseCase.getCurrentStatus();
      
      currentStatusResult.fold(
        (failure) {},
        (status) {
          _updateOtaStatus(status);
        },
      );
    } catch (e) {
      // Silently handle errors
    }
  }

  void dispose() {
    _stopProgressMonitoring();
  }
}