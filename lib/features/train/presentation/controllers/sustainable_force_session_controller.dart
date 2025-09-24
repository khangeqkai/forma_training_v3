import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../training_devices/presentation/providers/training_device_providers.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../../domain/entities/sustainable_force_session_entity.dart';
import '../../domain/usecases/save_sustainable_force_session_usecase.dart';
import '../../domain/usecases/get_sustainable_force_sessions_usecase.dart';
import '../providers/sustainable_force_session_providers.dart';

part 'sustainable_force_session_controller.freezed.dart';
part 'sustainable_force_session_controller.g.dart';

@freezed
class SustainableForceSessionState with _$SustainableForceSessionState {
  const factory SustainableForceSessionState({
    @Default(false) bool isLoading,
    @Default(false) bool isSaving,
    @Default([]) List<SustainableForceSessionEntity> sessions,
    SustainableForceSessionEntity? currentSession,
    String? error,
  }) = _SustainableForceSessionState;
}

@Riverpod(keepAlive: true)
class SustainableForceSessionController extends _$SustainableForceSessionController {
  @override
  SustainableForceSessionState build() {
    return const SustainableForceSessionState();
  }

  /// Save a sustainable force session with the provided data
  Future<void> saveSustainableForceSession({
    required String sessionRating,
    String? deviceId,
    String? notes,
    double? currentWeight,
    String? boulderingScale,
    String? boulderingGrade,
    String? sportClimbingScale,
    String? sportClimbingGrade,
  }) async {
    state = state.copyWith(isSaving: true, error: null);

    try {
      // Get current user
      final user = ref.read(currentUserProvider);
      if (user == null) {
        throw Exception('User not found');
      }

      // Get training session data
      final trainingState = ref.read(trainingModeControllerProvider);
      final unsavedSession = trainingState.unsavedSession;

      if (unsavedSession == null) {
        throw Exception('No training session data available');
      }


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
          // Look up custom device from database
          try {
            final devicesUsecase = ref.read(getUserTrainingDevicesUsecaseProvider);
            final devicesResult = await devicesUsecase(user.id);

            devicesResult.fold(
              (failure) {
                // Device fetch failed - continue without snapshot
              },
              (devices) {
                try {
                  final device = devices.firstWhere((d) => d.id == deviceId);
                  deviceName = device.nickname;
                  deviceSizeMm = device.sizeMm;
                  deviceColorHex = device.colorHex;
                } catch (e) {
                  // Device not found - continue without snapshot
                }
              },
            );
          } catch (e) {
            // Error during device fetch - continue without snapshot
          }
        }
      }

      final usecase = ref.read(saveSustainableForceSessionUseCaseProvider);
      final params = SaveSustainableForceSessionParams(
        userId: user.id,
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
        maxPullLeft: unsavedSession.leftMaxValue,
        maxPullRight: unsavedSession.rightMaxValue,
        workloadLeft: unsavedSession.leftEffortTotal,
        workloadRight: unsavedSession.rightEffortTotal,
        temporalDataBlob: unsavedSession.temporalDataBlob,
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
        error: 'Failed to save sustainable force session. Please try again.',
      );
    }
  }

  /// Get all sustainable force sessions for a user
  Future<void> getSustainableForceSessions(String userId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final usecase = ref.read(getSustainableForceSessionsUseCaseProvider);
      final params = GetSustainableForceSessionsParams.all(userId: userId);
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
        error: 'Failed to get sustainable force sessions. Please try again.',
      );
    }
  }

  /// Get recent sustainable force sessions for a user
  Future<void> getRecentSustainableForceSession(String userId, {int limit = 10}) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final usecase = ref.read(getSustainableForceSessionsUseCaseProvider);
      final params = GetSustainableForceSessionsParams.recent(userId: userId, limit: limit);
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
        error: 'Failed to get recent sustainable force sessions. Please try again.',
      );
    }
  }

  /// Get sustainable force sessions within a date range
  Future<void> getSustainableForceSessionsByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final usecase = ref.read(getSustainableForceSessionsUseCaseProvider);
      final params = GetSustainableForceSessionsParams.dateRange(userId: userId, startDate: startDate, endDate: endDate);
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
        error: 'Failed to get sustainable force sessions by date range. Please try again.',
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
    state = const SustainableForceSessionState();
  }

  /// Clear current session (useful for memory management)
  void clearCurrentSession() {
    state = state.copyWith(currentSession: null);
  }
}