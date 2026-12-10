import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/train/domain/entities/repetition_entity.dart';
import 'package:forma_training/features/train/domain/entities/set_entity.dart';
import 'package:forma_training/features/train/domain/services/training_configuration_editor_service.dart';

RepetitionEntity _rep(String id, int seconds) => RepetitionEntity(
    id: id,
    type: RepetitionType.left,
    durationSeconds: seconds,
    targetLoad: 20);

SetEntity _set(String id, int order, List<RepetitionEntity> reps) =>
    SetEntity(id: id, name: id, orderIndex: order, repetitions: reps);

void main() {
  const service = TrainingConfigurationEditorService();
  final sets = [
    _set('a', 0, [_rep('a1', 1), _rep('a2', 2)]),
    _set('b', 1, [_rep('b1', 3), _rep('b2', 4)]),
    _set('c', 2, [_rep('c1', 5)]),
  ];

  List<int> seconds(SetEntity s) =>
      s.repetitions.map((r) => r.durationSeconds).toList();

  test('copies whole sets in display order, not tap order', () {
    final result = service.copySelected(
      sets,
      copyCount: 1,
      // Tapped c first, then a
      selectedSetIds: {'c', 'a'},
      selectedRepIds: {'c1', 'a1', 'a2'},
    );
    expect(result.sets.map((s) => s.name), ['a', 'b', 'c', 'a', 'c']);
    expect(result.sets.map((s) => s.orderIndex), [0, 1, 2, 3, 4]);
  });

  test('a mixed selection copies the whole set and the loose rep', () {
    final result = service.copySelected(
      sets,
      copyCount: 1,
      selectedSetIds: {'a'},
      selectedRepIds: {'a1', 'a2', 'b2'},
    );
    expect(result.sets.length, 4);
    expect(seconds(result.sets[0]), [1, 2]);
    expect(seconds(result.sets[1]), [3, 4, 4]);
    expect(seconds(result.sets[3]), [1, 2]);
    expect(result.selectedSetIds, isEmpty);
    expect(result.selectedRepIds, isEmpty);
  });

  test('reps only are copied within their sets', () {
    final result = service.copySelected(
      sets,
      copyCount: 2,
      selectedSetIds: {},
      selectedRepIds: {'a1', 'c1'},
    );
    expect(result.sets.length, 3);
    expect(seconds(result.sets[0]), [1, 2, 1, 1]);
    expect(seconds(result.sets[2]), [5, 5, 5]);
  });
}
