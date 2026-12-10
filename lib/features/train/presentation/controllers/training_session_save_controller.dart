import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../domain/usecases/save_training_session_usecase.dart';
import '../providers/training_session_save_providers.dart';
import '../providers/max_pull_data_provider.dart';

part 'training_session_save_controller.g.dart';

/// Orchestrates persisting / discarding a completed structured training
/// session. Gathers Riverpod-backed device max-pull statistics, then delegates
/// all business logic and database access to the use case / data layer.
///
/// The in-flight guard, snackbars and navigation stay in the page (presentation
/// concerns); this controller only performs the data work and returns the
/// outcome.
@riverpod
class TrainingSessionSaveController extends _$TrainingSessionSaveController {
  @override
  void build() {}

  /// Persist a completed session. Returns [Right] with the new session's id
  /// on success or [Left] with a [Failure] describing what went wrong.
  Future<Either<Failure, String>> saveSession({
    required String userId,
    required String sessionTempId,
    required TrainingProfileEntity profile,
    TrainingDeviceEntity? device,
    String? sessionRating,
    String? notes,
    double? currentWeight,
    String? boulderingScale,
    String? boulderingGrade,
    String? sportClimbingScale,
    String? sportClimbingGrade,
  }) async {
    // Gather device max-pull statistics (Riverpod) for the device snapshot.
    double? maxLeftKg;
    double? maxRightKg;
    bool hasDeviceMaxPullData = false;
    if (device != null) {
      try {
        final maxPullStats = await ref.read(
          maxPullStatisticsByDeviceProvider(device.id).future,
        );
        maxLeftKg = maxPullStats.leftHandMax;
        maxRightKg = maxPullStats.rightHandMax;
        hasDeviceMaxPullData = true;
      } on Failure catch (e) {
        // A device with no max pull yet is saved without one. Any other
        // failure means the maxes are unknown: saving would record the
        // session as if the device had none.
        if (e.code != noMaxPullDataCode) return Left(e);
        debugPrint(
            '⚠️ [SaveSession] No max pull data for device ${device.nickname}');
      } catch (e) {
        return Left(DatabaseFailure(
          'Could not read the max pull of ${device.nickname}: $e',
          'device_max_pull_read_failed',
        ));
      }
    }

    final usecase = ref.read(saveTrainingSessionUsecaseProvider);
    return usecase(
      SaveTrainingSessionParams(
        userId: userId,
        sessionTempId: sessionTempId,
        profile: profile,
        device: device,
        maxLeftKg: maxLeftKg,
        maxRightKg: maxRightKg,
        hasDeviceMaxPullData: hasDeviceMaxPullData,
        sessionRating: sessionRating,
        notes: notes,
        currentWeight: currentWeight,
        boulderingScale: boulderingScale,
        boulderingGrade: boulderingGrade,
        sportClimbingScale: sportClimbingScale,
        sportClimbingGrade: sportClimbingGrade,
      ),
    );
  }

  /// Discard a session by clearing its local breakdown records.
  Future<Either<Failure, void>> discardSession(String sessionTempId) async {
    final repository = ref.read(trainingSessionSaveRepositoryProvider);
    final result = await repository.discardSession(sessionTempId);
    return result.fold(
      (failure) {
        debugPrint(
            '❌ [SaveSession] Failed to discard session: ${failure.message}');
        return Left<Failure, void>(failure);
      },
      (_) => const Right<Failure, void>(null),
    );
  }
}
