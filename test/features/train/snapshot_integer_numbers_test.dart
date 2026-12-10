import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/analytics/domain/entities/training_session_analytics_entity.dart';
import 'package:forma_training/features/train/domain/services/training_snapshot_service.dart';

void main() {
  // dart2js writes an integral double as `76`; native jsonDecode gives an int.
  group('snapshot arrays written by the browser build', () {
    test('climbing metrics accept an integer weight', () {
      final array = jsonDecode('[76,"V-scale","V6",null,null]') as List;
      final snapshot = ClimbingMetricsSnapshot.fromJsonArray(array);
      expect(snapshot.weightKg, 76.0);
      expect(snapshot.boulderingGrade, 'V6');
    });

    test('climbing metrics accept a null weight', () {
      final array = jsonDecode('[null,"V-scale","V6",null,null]') as List;
      expect(ClimbingMetricsSnapshot.fromJsonArray(array).weightKg, isNull);
    });

    test('parseClimbingMetricsSnapshot accepts int and null weight', () {
      expect(
        TrainingSnapshotService.parseClimbingMetricsSnapshot(
            '[76,null,null,null,null]')!['weight_kg'],
        76.0,
      );
      expect(
        TrainingSnapshotService.parseClimbingMetricsSnapshot(
            '[null,"V-scale","V6",null,null]')!['weight_kg'],
        isNull,
      );
    });

    test('device snapshot accepts an integer size', () {
      final parsed = TrainingSnapshotService.parseDeviceSnapshot(
          '["id","Edge",20,"#FF4CAF50",40,null]');
      expect(parsed!['size_mm'], 20.0);
      expect(parsed['max_left_kg'], 40.0);
      final entity = DeviceSnapshot.fromJsonArray(
          jsonDecode('["id","Edge",20,"#FF4CAF50",40,null]') as List);
      expect(entity.sizeMm, 20.0);
    });
  });
}
