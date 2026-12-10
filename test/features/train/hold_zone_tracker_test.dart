import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/train/domain/entities/repetition_entity.dart';
import 'package:forma_training/features/train/domain/entities/training_session_state_entity.dart';
import 'package:forma_training/features/train/domain/services/hold_zone_tracker.dart';
import 'package:forma_training/features/train/domain/services/structured_training_target_service.dart';

void main() {
  const zone = StructuredTrainingTargetZone(
    targetValue: 24,
    lowerBound: 21.6,
    upperBound: 26.4,
    zonePercentage: 10,
  );
  const reps = [
    RepetitionEntity(id: 'l', type: RepetitionType.left, durationSeconds: 7),
    RepetitionEntity(id: 'r', type: RepetitionType.rest, durationSeconds: 20),
  ];
  const hold = TrainingSessionStateEntity(
    profileId: 'p',
    repetitions: reps,
    isActive: true,
    isInHoldPhase: true,
  );

  group('measure', () {
    test('during a hold, compares the force with the zone', () {
      expect(HoldZoneTracker.measure(hold, 24, zone), HoldZone.inZone);
      expect(HoldZoneTracker.measure(hold, 21.6, zone), HoldZone.inZone);
      expect(HoldZoneTracker.measure(hold, 26.4, zone), HoldZone.inZone);
      expect(HoldZoneTracker.measure(hold, 16, zone), HoldZone.under);
      expect(HoldZoneTracker.measure(hold, 31, zone), HoldZone.over);
    });

    test('is none before the hold, without a zone, and during rest', () {
      expect(
        HoldZoneTracker.measure(hold.copyWith(isInHoldPhase: false), 24, zone),
        HoldZone.none,
      );
      expect(HoldZoneTracker.measure(hold, 24, null), HoldZone.none);
      expect(
        HoldZoneTracker.measure(
            hold.copyWith(currentRepIndex: 1, isInRestPhase: true), 24, zone),
        HoldZone.none,
      );
    });

    test('a finished rep is none, a failed one stays under', () {
      final down = hold.copyWith(isInHoldPhase: false, isShowingDown: true);
      expect(HoldZoneTracker.measure(down, 24, zone), HoldZone.none);
      expect(
        HoldZoneTracker.measure(down.copyWith(isFailedDown: true), 24, zone),
        HoldZone.under,
      );
    });
  });

  group('update', () {
    final t0 = DateTime(2026, 12, 10, 12);
    DateTime at(int ms) => t0.add(Duration(milliseconds: ms));

    test('starting and ending a hold show at once', () {
      final tracker = HoldZoneTracker();
      expect(tracker.update(HoldZone.inZone, at(0)), HoldZone.inZone);
      expect(tracker.update(HoldZone.none, at(10)), HoldZone.none);
    });

    test('a change between zones shows once it has lasted 0.5 s', () {
      final tracker = HoldZoneTracker()..update(HoldZone.inZone, at(0));
      expect(tracker.update(HoldZone.under, at(100)), HoldZone.inZone);
      expect(tracker.update(HoldZone.under, at(400)), HoldZone.inZone);
      expect(tracker.update(HoldZone.under, at(600)), HoldZone.under);
    });

    test('a wobble back into the zone restarts the wait', () {
      final tracker = HoldZoneTracker()..update(HoldZone.inZone, at(0));
      tracker.update(HoldZone.over, at(100));
      expect(tracker.update(HoldZone.inZone, at(300)), HoldZone.inZone);
      expect(tracker.update(HoldZone.over, at(500)), HoldZone.inZone);
      expect(tracker.update(HoldZone.over, at(900)), HoldZone.inZone);
      expect(tracker.update(HoldZone.over, at(1000)), HoldZone.over);
    });
  });
}
