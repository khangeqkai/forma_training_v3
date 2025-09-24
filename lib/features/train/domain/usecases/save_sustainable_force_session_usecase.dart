import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/sustainable_force_session_entity.dart';
import '../repositories/sustainable_force_session_repository.dart';

class SaveSustainableForceSessionUseCase {
  final SustainableForceSessionRepository repository;

  SaveSustainableForceSessionUseCase(this.repository);

  Future<Either<Failure, SustainableForceSessionEntity>> call(
    SaveSustainableForceSessionParams params,
  ) async {
    try {
      // Create the session entity with generated ID and timestamps
      final sessionId = params.id ?? _generateSessionId();

      final session = SustainableForceSessionEntity(
        id: sessionId,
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

      final result = await repository.createSustainableForceSession(session);

      return result;
    } catch (e) {
      rethrow;
    }
  }

  String _generateSessionId() {
    // Generate a UUID for PowerSync compatibility
    const uuid = Uuid();
    return uuid.v4();
  }
}

class SaveSustainableForceSessionParams {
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

  SaveSustainableForceSessionParams({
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