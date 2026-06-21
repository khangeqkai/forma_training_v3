import 'dart:typed_data';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/max_pull_session_entity.dart';
import '../../domain/usecases/save_max_pull_session_usecase.dart';
import '../../domain/usecases/get_max_pull_sessions_usecase.dart';
import '../providers/max_pull_session_providers.dart';
import '../../../training_devices/presentation/providers/training_device_providers.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';

part 'max_pull_session_controller.g.dart';
part 'max_pull_session_controller.freezed.dart';

@freezed
class MaxPullSessionState with _$MaxPullSessionState {
  const factory MaxPullSessionState({
    @Default(false) bool isLoading,
    @Default(false) bool isSaving,
    @Default([]) List<MaxPullSessionEntity> sessions,
    MaxPullSessionEntity? currentSession,
    String? error,
  }) = _MaxPullSessionState;
}

@riverpod
class MaxPullSessionController extends _$MaxPullSessionController {
  @override
  MaxPullSessionState build() {
    return const MaxPullSessionState();
  }

  /// Save a max pull session with the provided data
  Future<void> saveMaxPullSession({
    required String userId,
    required String sessionRating,
    String? deviceId,
    String? notes,
    double? currentWeight,
    String? boulderingScale,
    String? boulderingGrade,
    String? sportClimbingScale,
    String? sportClimbingGrade,
    required double maxPullLeft,
    required double maxPullRight,
    required double workloadLeft,
    required double workloadRight,
    Uint8List? temporalDataBlob,
  }) async {
    // Defense-in-depth single-flight guard: ignore a concurrent save request
    // while one is already in flight (prevents duplicate session rows).
    if (state.isSaving) return;
    state = state.copyWith(isSaving: true, error: null);

    try {
      // Fetch device snapshot data if deviceId is provided
      String? deviceName;
      double? deviceSizeMm;
      String? deviceColorHex;

      if (deviceId != null) {
        // Check if this is the standard device (fixed UUID)
        if (deviceId == '00000000-0000-0000-0000-000000000001') {
          // Use standard device info directly
          final standardDevice = TrainingDeviceEntity.standardDevice;
          deviceName = standardDevice.nickname;
          deviceSizeMm = standardDevice.sizeMm;
          deviceColorHex = standardDevice.colorHex;
        } else {
          // Look up the custom device to capture a snapshot of its details for
          // historical preservation. If it can't be resolved, fail fast — never
          // persist a session with a missing device snapshot (NO-FALLBACK
          // policy). The page keeps the unsaved session and surfaces the error.
          final devicesUsecase =
              ref.read(getUserTrainingDevicesUsecaseProvider);
          final devicesResult = await devicesUsecase(userId);

          final snapshotError = devicesResult.fold<String?>(
            (failure) => 'Could not load your devices: ${failure.message}',
            (devices) {
              final matches = devices.where((d) => d.id == deviceId);
              if (matches.isEmpty) {
                return 'Selected device not found. Please reselect your device.';
              }
              final device = matches.first;
              deviceName = device.nickname;
              deviceSizeMm = device.sizeMm;
              deviceColorHex = device.colorHex;
              return null;
            },
          );

          if (snapshotError != null) {
            state = state.copyWith(isSaving: false, error: snapshotError);
            return;
          }
        }
      }

      final usecase = ref.read(saveMaxPullSessionUsecaseProvider);
      final params = SaveMaxPullSessionParams(
        userId: userId,
        sessionRating: sessionRating,
        deviceId: deviceId,
        // Device snapshot fields for historical preservation
        deviceName: deviceName,
        deviceSizeMm: deviceSizeMm,
        deviceColorHex: deviceColorHex,
        notes: notes,
        currentWeight: currentWeight,
        boulderingScale: boulderingScale,
        boulderingGrade: boulderingGrade,
        sportClimbingScale: sportClimbingScale,
        sportClimbingGrade: sportClimbingGrade,
        maxPullLeft: maxPullLeft,
        maxPullRight: maxPullRight,
        workloadLeft: workloadLeft,
        workloadRight: workloadRight,
        temporalDataBlob: temporalDataBlob,
      );

      final result = await usecase(params);

      result.fold(
        (failure) {
          state = state.copyWith(
            isSaving: false,
            error: failure.message,
          );
        },
        (session) {
          state = state.copyWith(
            isSaving: false,
            currentSession: session,
            error: null,
          );
        },
      );
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: 'Failed to save max pull session. Please try again.',
      );
    }
  }

  /// Get all max pull sessions for a user
  Future<void> getMaxPullSessions(String userId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final usecase = ref.read(getMaxPullSessionsUsecaseProvider);
      final params = GetMaxPullSessionsParams.all(userId);
      final result = await usecase(params);

      result.fold(
        (failure) {
          state = state.copyWith(
            isLoading: false,
            error: failure.message,
          );
        },
        (sessions) {
          state = state.copyWith(
            isLoading: false,
            sessions: sessions,
            error: null,
          );
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to get max pull sessions. Please try again.',
      );
    }
  }

  /// Get recent max pull sessions for a user
  Future<void> getRecentMaxPullSessions(String userId, {int limit = 10}) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final usecase = ref.read(getMaxPullSessionsUsecaseProvider);
      final params = GetMaxPullSessionsParams.recent(userId, limit: limit);
      final result = await usecase(params);

      result.fold(
        (failure) {
          state = state.copyWith(
            isLoading: false,
            error: failure.message,
          );
        },
        (sessions) {
          state = state.copyWith(
            isLoading: false,
            sessions: sessions,
            error: null,
          );
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to get recent max pull sessions. Please try again.',
      );
    }
  }

  /// Get max pull sessions within a date range
  Future<void> getMaxPullSessionsByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final usecase = ref.read(getMaxPullSessionsUsecaseProvider);
      final params =
          GetMaxPullSessionsParams.byDateRange(userId, startDate, endDate);
      final result = await usecase(params);

      result.fold(
        (failure) {
          state = state.copyWith(
            isLoading: false,
            error: failure.message,
          );
        },
        (sessions) {
          state = state.copyWith(
            isLoading: false,
            sessions: sessions,
            error: null,
          );
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error:
            'Failed to get max pull sessions by date range. Please try again.',
      );
    }
  }

  /// Clear any error message
  void clearError() {
    if (state.error != null) {
      state = state.copyWith(error: null);
    }
  }

  /// Reset the controller state
  void reset() {
    state = const MaxPullSessionState();
  }

  /// Clear current session (useful for memory management)
  void clearCurrentSession() {
    state = state.copyWith(currentSession: null);
  }
}
