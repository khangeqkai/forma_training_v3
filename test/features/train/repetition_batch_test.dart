import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/train/domain/entities/repetition_entity.dart';
import 'package:forma_training/features/train/domain/entities/set_entity.dart';
import 'package:forma_training/features/train/domain/services/repetition_batch.dart';
import 'package:forma_training/features/train/domain/services/training_configuration_editor_service.dart';

const _left = RepetitionType.left;
const _right = RepetitionType.right;
const _rest = RepetitionType.rest;

RepetitionEntity _rep(String id, RepetitionType type, int seconds,
        [double? target]) =>
    RepetitionEntity(
        id: id, type: type, durationSeconds: seconds, targetLoad: target);

SetEntity _set(String id, int order, List<RepetitionEntity> reps) =>
    SetEntity(id: id, name: null, orderIndex: order, repetitions: reps);

void main() {
  var next = 0;
  String newId() => 'n${next++}';
  setUp(() => next = 0);

  group('RepetitionRun', () {
    test('switches hands with a rest between, none after the last rep', () {
      final reps = const RepetitionRun(
        firstHand: _right,
        repsPerHand: 2,
        order: RepOrder.alternate,
        holdSeconds: 7,
        leftTarget: 24,
        rightTarget: 22,
        restBetweenSeconds: 25,
      ).build(newId);
      expect(reps.map((r) => r.type),
          [_right, _rest, _left, _rest, _right, _rest, _left]);
      expect(reps.map((r) => r.durationSeconds), [7, 25, 7, 25, 7, 25, 7]);
      // Each hand keeps its own target
      expect(reps.map((r) => r.targetLoad), [22, null, 24, null, 22, null, 24]);
      expect(reps.map((r) => r.id).toSet().length, 7);
    });

    test('one hand, no rest: back-to-back reps', () {
      final reps = const RepetitionRun(
        firstHand: _left,
        repsPerHand: 3,
        order: RepOrder.sameHand,
        holdSeconds: 10,
        leftTarget: 80,
        rightTarget: null,
        restBetweenSeconds: 0,
      ).build(newId);
      expect(reps.map((r) => r.type), [_left, _left, _left]);
    });

    test('one hand, then the other: the same count on each hand', () {
      RepetitionRun run(int perHand) => RepetitionRun(
            firstHand: _right,
            repsPerHand: perHand,
            order: RepOrder.oneHandThenOther,
            holdSeconds: 7,
            leftTarget: 24,
            rightTarget: 22,
            restBetweenSeconds: 0,
          );
      expect(run(3).build(newId).map((r) => r.type),
          [_right, _right, _right, _left, _left, _left]);
      expect(run(1).build(newId).map((r) => r.type), [_right, _left]);
      expect(run(3).repCount, 6);
    });

    test('one hand, then the other keeps each hand\'s target and the rests',
        () {
      final reps = const RepetitionRun(
        firstHand: _left,
        repsPerHand: 2,
        order: RepOrder.oneHandThenOther,
        holdSeconds: 7,
        leftTarget: 24,
        rightTarget: 22,
        restBetweenSeconds: 25,
      ).build(newId);
      expect(reps.map((r) => r.type),
          [_left, _rest, _left, _rest, _right, _rest, _right]);
      expect(reps.map((r) => r.targetLoad), [24, null, 24, null, 22, null, 22]);
    });

    test('a hand without a target is refused', () {
      expect(
        () => const RepetitionRun(
          firstHand: _left,
          repsPerHand: 1,
          order: RepOrder.alternate,
          holdSeconds: 7,
          leftTarget: 80,
          rightTarget: null,
          restBetweenSeconds: 0,
        ).build(newId),
        throwsArgumentError,
      );
    });
  });

  group('NextRepStart', () {
    final sets = [
      _set('a', 0, [
        _rep('a1', _left, 7, 24),
        _rep('a2', _rest, 25),
        _rep('a3', _right, 7, 22),
        _rep('a4', _rest, 120),
      ]),
      _set('b', 1, [_rep('b1', _left, 10, 26)]),
      _set('c', 2, []),
    ];

    test('the other hand, last values, the rest between reps', () {
      final start = NextRepStart.forSet(sets, 'b');
      expect(start.hand, _right);
      expect(start.holdSeconds, 10);
      expect(start.leftTarget, 26);
      expect(start.rightTarget, 22);
      // The 120 s rest closes the set, it is not between reps
      expect(start.restBetweenSeconds, 25);
    });

    test('an empty set starts on the left with the workout so far', () {
      final start = NextRepStart.forSet(sets, 'c');
      expect(start.hand, _left);
      expect(start.holdSeconds, 10);
    });

    test('an empty workout has nothing to start from', () {
      final start = NextRepStart.forSet([_set('x', 0, [])], 'x');
      expect(start.hand, _left);
      expect(start.holdSeconds, isNull);
      expect(start.leftTarget, isNull);
      expect(start.restBetweenSeconds, isNull);
    });
  });

  group('quick picks and editing a selection', () {
    const service = TrainingConfigurationEditorService();
    final sets = [
      _set('a', 0, [
        _rep('a1', _left, 7, 80),
        _rep('a2', _rest, 25),
        _rep('a3', _right, 10, 80),
        _rep('a4', _rest, 120),
      ]),
      _set('b', 1, [_rep('b1', _rest, 25)]),
    ];

    test('groups: all, reps, rests by length', () {
      final groups = RepGroup.of(sets);
      expect(groups.map((g) => g.kind), [
        RepGroupKind.all,
        RepGroupKind.work,
        RepGroupKind.rest,
        RepGroupKind.rest
      ]);
      expect(groups[2].restSeconds, 25);
      expect(groups[2].ids, {'a2', 'b1'});
      expect(groups[3].ids, {'a4'});
    });

    test('a set counts as selected only when all its reps are', () {
      final state = service.selectReps(sets, {'a2', 'b1'});
      expect(state.selectedSetIds, {'b'});
      expect(state.selectedRepIds, {'a2', 'b1'});
    });

    test('an edit changes only what it names, keeping the rest', () {
      final edited = service.editRepetitions(
        sets,
        repIds: {'a1', 'a2', 'a3'},
        edit: const RepetitionEdit(targetLoad: 85, restSeconds: 30),
      );
      final a = edited[0].repetitions;
      expect(a.map((r) => r.targetLoad), [85, null, 85, null]);
      // Holds were mixed and not changed
      expect(a.map((r) => r.durationSeconds), [7, 30, 10, 120]);
      expect(a.map((r) => r.id), ['a1', 'a2', 'a3', 'a4']);
      // Not selected
      expect(edited[1].repetitions.single.durationSeconds, 25);
    });
  });

  group('review fixes', () {
    const service = TrainingConfigurationEditorService();

    test('a run after a rep starts with the same rest', () {
      const run = RepetitionRun(
        firstHand: _left,
        repsPerHand: 1,
        order: RepOrder.alternate,
        holdSeconds: 7,
        leftTarget: 80,
        rightTarget: 80,
        restBetweenSeconds: 25,
        restFirst: true,
      );
      expect(
          run.build(newId).map((r) => r.type), [_rest, _left, _rest, _right]);
      expect(run.restCount, 2);
      final start = NextRepStart.forSet([
        _set('a', 0, [_rep('a1', _right, 7, 80)]),
      ], 'a');
      expect(start.setEndsWithRep, isTrue);
    });

    test('ticking every rep of a set selects the set, as a pick does', () {
      final sets = [
        _set('a', 0, [_rep('a1', _left, 7, 80), _rep('a2', _right, 7, 80)]),
      ];
      var state = service.toggleRepSelection(sets,
          repId: 'a1', selectedSetIds: {}, selectedRepIds: {});
      expect(state.selectedSetIds, isEmpty);
      state = service.toggleRepSelection(sets,
          repId: 'a2',
          selectedSetIds: state.selectedSetIds,
          selectedRepIds: state.selectedRepIds);
      expect(state.selectedSetIds, {'a'});
      // A selected set's reps are counted once
      expect(
          TrainingConfigurationEditorService.selectedCount(sets,
              selectedSetIds: state.selectedSetIds,
              selectedRepIds: state.selectedRepIds),
          2);
    });

    test('no pick repeats "all"', () {
      final groups = RepGroup.of([
        _set('a', 0, [_rep('a1', _left, 7, 80), _rep('a2', _right, 7, 80)]),
      ]);
      expect(groups.map((g) => g.kind), [RepGroupKind.all]);
    });
  });
}
