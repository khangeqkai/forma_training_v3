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
  
  double get progressPercentage => 
      currentStatus?.progressPercentage.toDouble() ?? 0.0;

  String get statusMessage => 
      currentStatus?.statusMessage ?? 'Ready';
}

@Riverpod(keepAlive: true)
class OtaController extends _$OtaController {
  StreamSubscription<Either<Failure, OtaStatusEntity>>? _statusSubscription;
  Timer? _progressTimer;

  @override
  OtaControllerState build() {
    ref.onDispose(() {
      dispose();
    });

    return const OtaControllerState();
  }

  /// Load available firmware from remote storage
  Future<void> loadAvailableFirmware({
    String? currentVersion,
    String? hardwareVersion,
    bool stableOnly = true,
  }) async {
    if (state.isLoadingFirmware) return;

    state = state.copyWith(
      isLoadingFirmware: true,
      error: null,
    );

    try {
      final useCase = ref.read(checkFirmwareUpdatesUseCaseProvider);
      final result = await useCase(
        currentVersion: currentVersion,
        hardwareVersion: hardwareVersion,
        stableOnly: stableOnly,
      );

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
          // Test CRC32 implementation first
          Crc32Service.testCrc32Implementation();
          
          // Compute CRC32 for the downloaded firmware
          final crc32 = Crc32Service.calculateCrc32(firmwareData);
          final crc32Hex = Crc32Service.crc32ToHex(crc32);
          
          debugPrint('DEBUG: Downloaded firmware - Size: ${firmwareData.length} bytes, CRC32: $crc32Hex (0x${crc32.toRadixString(16).padLeft(8, '0').toUpperCase()})');
          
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
          debugPrint('DEBUG: OTA service initialized successfully, starting progress monitoring...');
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
      await useCase();

      _stopProgressMonitoring();
      state = state.copyWith(
        isOtaInProgress: false,
        showProgress: false,
        currentSession: state.currentSession?.copyWith(
          state: const OtaSessionState.aborted(),
          completedAt: DateTime.now(),
        ),
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Failed to abort OTA update: $e',
      );
    }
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

    debugPrint('DEBUG: Starting progress monitoring...');
    
    // Monitor OTA status stream
    final monitorUseCase = ref.read(monitorOtaProgressUseCaseProvider);
    debugPrint('DEBUG: About to create stream subscription...');
    _statusSubscription = monitorUseCase().listen(
      (statusResult) {
        debugPrint('DEBUG: Controller received status result: ${statusResult.isLeft ? 'failure' : 'success'}');
        statusResult.fold(
          (failure) {
            debugPrint('DEBUG: Controller stream failure: ${failure.message}');
            state = state.copyWith(error: failure.message);
          },
          (status) {
            debugPrint('DEBUG: Controller stream success, calling _updateOtaStatus');
            _updateOtaStatus(status);
          },
        );
      },
      onError: (error) {
        debugPrint('DEBUG: Controller stream error: $error');
        state = state.copyWith(error: 'OTA monitoring error: $error');
      },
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
    debugPrint('DEBUG: Controller updating OTA status - Code: ${status.statusCode.displayName}, Progress: ${status.progressPercentage}%');
    state = state.copyWith(currentStatus: status);
    debugPrint('DEBUG: Controller state updated - new progressPercentage getter: ${state.progressPercentage}%');

    // Update session state based on OTA status
    if (state.currentSession != null) {
      OtaSessionState sessionState;
      String currentPhase;

      if (status.isActive) {
        sessionState = const OtaSessionState.transferring();
        currentPhase = 'Transferring firmware (${status.progressPercentage}%)';
      } else if (status.isSuccess) {
        sessionState = const OtaSessionState.completed();
        currentPhase = 'Update completed successfully';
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

  void _handleOtaCompletion(bool success) {
    _stopProgressMonitoring();
    
    state = state.copyWith(
      isOtaInProgress: false,
      currentSession: state.currentSession?.copyWith(
        completedAt: DateTime.now(),
      ),
    );

    if (!success && state.currentStatus != null) {
      state = state.copyWith(
        error: state.currentStatus!.statusCode.errorDescription,
      );
    }
  }

  void _getCurrentStatusOnce() async {
    try {
      debugPrint('DEBUG: Attempting to get current OTA status...');
      final monitorUseCase = ref.read(monitorOtaProgressUseCaseProvider);
      final currentStatusResult = await monitorUseCase.getCurrentStatus();
      
      currentStatusResult.fold(
        (failure) {
          debugPrint('DEBUG: Failed to get current status: ${failure.message}');
        },
        (status) {
          debugPrint('DEBUG: Got current status - Code: ${status.statusCode.displayName}, Progress: ${status.progressPercentage}%');
          _updateOtaStatus(status);
        },
      );
    } catch (e) {
      debugPrint('DEBUG: Exception getting current status: $e');
    }
  }

  void dispose() {
    _stopProgressMonitoring();
  }
}