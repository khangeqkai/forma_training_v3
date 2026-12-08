import 'dart:typed_data';

import 'package:forma_training/features/analytics/domain/entities/training_breakdown_analytics_entity.dart';
import 'package:forma_training/features/analytics/domain/entities/training_session_analytics_entity.dart';
import 'package:forma_training/features/train/domain/entities/max_pull_session_entity.dart';

// Times are local, like those read back from the database.

MaxPullSessionEntity maxPullSession({
  String? notes,
  Uint8List? blob,
  bool unreadable = false,
}) =>
    MaxPullSessionEntity(
      id: 'mp-1',
      userId: 'u-1',
      sessionRating: 'good',
      deviceName: 'Edge 20',
      deviceSizeMm: 20,
      notes: notes,
      currentWeight: 70,
      boulderingScale: 'V',
      boulderingGrade: 'V5',
      maxPullLeft: 52.3,
      maxPullRight: 49.8,
      workloadLeft: 0,
      workloadRight: 0,
      temporalDataBlob: blob,
      temporalDataUnreadable: unreadable,
      createdAt: DateTime(2026, 12, 8, 14, 30),
      updatedAt: DateTime(2026, 12, 8, 14, 30),
    );

TrainingSessionAnalyticsEntity trainingSession({
  String mode = 'percentMaxPull',
  String name = 'Repeaters',
}) =>
    TrainingSessionAnalyticsEntity(
      id: 'tr-1',
      userId: 'u-1',
      trainingProfileSnapshot: TrainingProfileSnapshot(
        name: name,
        deviceId: 'd-1',
        targetPowerMode: mode,
        sets: const [
          SetSnapshot(
            id: 's-1',
            name: 'Warm up',
            orderIndex: 0,
            repetitions: [
              RepSnapshot(
                  id: 'r-1', type: 'left', durationSeconds: 7, targetLoad: 80),
              RepSnapshot(id: 'r-2', type: 'rest', durationSeconds: 3),
            ],
          ),
        ],
      ),
      sessionRating: 'hard',
      deviceSnapshot: const DeviceSnapshot(
        deviceId: 'd-1',
        name: 'Edge 20',
        sizeMm: 20,
        colorHex: '#ffffff',
        maxLeftKg: 50,
        maxRightKg: 48,
      ),
      completionMap: const [
        [1]
      ],
      actualDurationSeconds: 10.2,
      allRepsCompleted: true,
      startedAt: DateTime(2026, 12, 8, 10),
      completedAt: DateTime(2026, 12, 8, 10, 0, 10),
      createdAt: DateTime(2026, 12, 8, 10, 0, 10),
    );

TrainingBreakdownAnalyticsEntity breakdownRep(
  int rep,
  String type,
  int startSecond, {
  Uint8List? blob,
}) =>
    TrainingBreakdownAnalyticsEntity(
      id: 'b-$rep',
      userId: 'u-1',
      sessionId: 'tr-1',
      setIndex: 1,
      repIndex: rep,
      repType: type,
      actualDurationSeconds: type == 'work' ? 7.1 : 3,
      actualMaxForce: type == 'work' ? 42.5 : null,
      actualAvgForce: type == 'work' ? 39.94 : null,
      timeAboveTargetSeconds: type == 'work' ? 6.5 : 0,
      repOutcome: type == 'work' ? 'success' : 'completed',
      temporalBlobData: blob,
      startedAt: DateTime(2026, 12, 8, 10, 0, startSecond),
      completedAt: DateTime(2026, 12, 8, 10, 0, startSecond + 7),
      createdAt: DateTime(2026, 12, 8, 10, 0, startSecond + 7),
    );
