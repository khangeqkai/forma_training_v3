import 'max_pull_session_entity.dart';

/// One max pull test, without its force recording: what history views need.
class MaxPullTestEntity {
  const MaxPullTestEntity({
    required this.id,
    required this.createdAt,
    required this.deviceId,
    required this.leftKg,
    required this.rightKg,
    required this.bodyWeightKg,
    required this.notes,
  });

  /// The test part of a full session record.
  factory MaxPullTestEntity.fromSession(MaxPullSessionEntity session) {
    return MaxPullTestEntity(
      id: session.id,
      createdAt: session.createdAt,
      deviceId: session.deviceId,
      leftKg: session.maxPullLeft,
      rightKg: session.maxPullRight,
      bodyWeightKg: session.currentWeight,
      notes: session.notes,
    );
  }

  final String id;

  /// Local time of the test.
  final DateTime createdAt;
  final String? deviceId;
  final double leftKg;
  final double rightKg;

  /// Body weight saved with the test; null on tests saved without one.
  final double? bodyWeightKg;
  final String? notes;

  /// The stronger hand's max.
  double get bestHandKg => leftKg > rightKg ? leftKg : rightKg;
}
