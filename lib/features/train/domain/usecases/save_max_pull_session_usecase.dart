import 'dart:typed_data';
import 'package:uuid/uuid.dart';
import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/max_pull_session_entity.dart';
import '../repositories/max_pull_session_repository.dart';

class SaveMaxPullSessionUseCase {
  final MaxPullSessionRepository repository;

  SaveMaxPullSessionUseCase(this.repository);

  /// Refuses a session with no force curve: the curve is what analytics,
  /// pull detection and export read, so a max pull without one is not a
  /// complete record.
  Future<Either<Failure, MaxPullSessionEntity>> call(
    SaveMaxPullSessionParams params,
  ) async {
    final blob = params.temporalDataBlob;
    if (blob == null || blob.isEmpty) {
      return const Left(ValidationFailure(
        'No force curve was recorded for this max pull, so it can\'t be '
            'saved. Discard it and pull again.',
        'max_pull_no_force_curve',
      ));
    }
    // Create the session entity with generated ID and timestamps
    final session = MaxPullSessionEntity(
      id: params.id ?? _generateSessionId(),
      userId: params.userId,
      sessionRating: params.sessionRating,
      deviceId: params.deviceId,
      // Device snapshot fields for historical preservation
      deviceName: params.deviceName,
      deviceSizeMm: params.deviceSizeMm,
      deviceColorHex: params.deviceColorHex,
      notes: params.notes,
      currentWeight: params.currentWeight,
      boulderingScale: params.boulderingScale,
      boulderingGrade: params.boulderingGrade,
      sportClimbingScale: params.sportClimbingScale,
      sportClimbingGrade: params.sportClimbingGrade,
      maxPullLeft: params.maxPullLeft,
      maxPullRight: params.maxPullRight,
      workloadLeft: params.workloadLeft,
      workloadRight: params.workloadRight,
      temporalDataBlob: params.temporalDataBlob,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    return await repository.createMaxPullSession(session);
  }

  String _generateSessionId() {
    // Generate a UUID for PowerSync compatibility
    const uuid = Uuid();
    return uuid.v4();
  }
}

class SaveMaxPullSessionParams {
  final String? id; // Optional - will be generated if not provided
  final String userId;
  final String sessionRating;
  final String? deviceId;
  // Device snapshot fields for historical preservation
  final String? deviceName;
  final double? deviceSizeMm;
  final String? deviceColorHex;
  final String? notes;
  final double? currentWeight;
  final String? boulderingScale;
  final String? boulderingGrade;
  final String? sportClimbingScale;
  final String? sportClimbingGrade;
  final double maxPullLeft;
  final double maxPullRight;
  final double workloadLeft;
  final double workloadRight;
  final Uint8List? temporalDataBlob;

  SaveMaxPullSessionParams({
    this.id,
    required this.userId,
    required this.sessionRating,
    this.deviceId,
    this.deviceName,
    this.deviceSizeMm,
    this.deviceColorHex,
    this.notes,
    this.currentWeight,
    this.boulderingScale,
    this.boulderingGrade,
    this.sportClimbingScale,
    this.sportClimbingGrade,
    required this.maxPullLeft,
    required this.maxPullRight,
    required this.workloadLeft,
    required this.workloadRight,
    this.temporalDataBlob,
  });
}