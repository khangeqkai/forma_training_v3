import 'dart:typed_data';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/max_pull_session_entity.dart';
import '../../domain/usecases/save_max_pull_session_usecase.dart';
import '../providers/max_pull_session_providers.dart';
import '../../../training_devices/presentation/providers/training_device_providers.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';

part 'max_pull_session_controller.g.dart';
part 'max_pull_session_controller.freezed.dart';

@freezed
class MaxPullSessionState with _$MaxPullSessionState {
  const factory MaxPullSessionState({
    @Default(false) bool isSaving,
    MaxPullSessionEntity? currentSession,
  }) = _MaxPullSessionState;
}

/// The outcome of [MaxPullSessionController.saveMaxPullSession]: the saved
/// session, or why it was not saved.
sealed class MaxPullSaveResult {
  const MaxPullSaveResult();
}

class MaxPullSaved extends MaxPullSaveResult {
  const MaxPullSaved(this.session);
  final MaxPullSessionEntity session;
}

class MaxPullSaveFailed extends MaxPullSaveResult {
  const MaxPullSaveFailed(this.message);
  final String message;
}

@riverpod
class MaxPullSessionController extends _$MaxPullSessionController {
  @override
  MaxPullSessionState build() {
    return const MaxPullSessionState();
  }

  /// Save a max pull session with the provided data.
  ///
  /// The result is returned, not left in state for the caller to read back:
  /// this provider is auto-dispose and nothing listens to it, so state set
  /// after an await could land on a disposed provider and a later read would
  /// see a fresh one with no error. The provider is also kept alive until the
  /// save finishes.
  Future<MaxPullSaveResult> saveMaxPullSession({
    required String userId,
    required String sessionRating,
    required String deviceId,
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
    // Defense-in-depth single-flight guard: refuse a concurrent save request
    // while one is already in flight (prevents duplicate session rows).
    if (state.isSaving) {
      return const MaxPullSaveFailed('A save is already in progress.');
    }
    final keepAlive = ref.keepAlive();
    state = state.copyWith(isSaving: true);

    try {
      // Capture a snapshot of the device's details for historical
      // preservation. If it can't be resolved, fail fast — never persist a
      // session with a missing device snapshot (NO-FALLBACK policy). The page
      // keeps the unsaved session and surfaces the error.
      final String deviceName;
      final double deviceSizeMm;
      final String deviceColorHex;

      if (deviceId == TrainingDeviceEntity.standardDevice.id) {
        final standardDevice = TrainingDeviceEntity.standardDevice;
        deviceName = standardDevice.nickname;
        deviceSizeMm = standardDevice.sizeMm;
        deviceColorHex = standardDevice.colorHex;
      } else {
        final devicesResult =
            await ref.read(getUserTrainingDevicesUsecaseProvider)(userId);
        String? problem;
        TrainingDeviceEntity? device;
        devicesResult.fold(
          (failure) => problem = 'Could not load your devices: ${failure.message}',
          (devices) {
            device = devices.where((d) => d.id == deviceId).firstOrNull;
            problem = device == null
                ? 'Selected device not found. Please reselect your device.'
                : null;
          },
        );
        final found = device;
        if (found == null) return MaxPullSaveFailed(problem!);
        deviceName = found.nickname;
        deviceSizeMm = found.sizeMm;
        deviceColorHex = found.colorHex;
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
      return result.fold(
        (failure) => MaxPullSaveFailed(failure.message),
        (session) {
          state = state.copyWith(currentSession: session);
          return MaxPullSaved(session);
        },
      );
    } catch (e) {
      return MaxPullSaveFailed('Failed to save max pull session: $e');
    } finally {
      state = state.copyWith(isSaving: false);
      keepAlive.close();
    }
  }
}
