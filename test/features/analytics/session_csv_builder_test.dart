import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/analytics/domain/entities/session_export_file.dart';
import 'package:forma_training/features/analytics/domain/services/session_csv_builder.dart';
import 'package:forma_training/features/train/domain/services/target_load_resolver.dart';

import 'session_export_fixtures.dart';

const _builder = SessionCsvBuilder();

final _bom = String.fromCharCode(0xFEFF);

List<String> _lines(String csv) {
  expect(csv.startsWith(_bom), isTrue, reason: 'UTF-8 BOM for Excel');
  return csv.substring(1).split('\r\n');
}

String _value(List<String> lines, String field) => lines
    .firstWhere((l) => l.startsWith('$field,'))
    .substring(field.length + 1);

final _localWithOffset =
    RegExp(r'^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d[+-]\d\d:\d\d$');

void main() {
  group('max pull export', () {
    test('writes the session block and every force sample', () async {
      final lines = _lines(await _builder.maxPull(maxPullSession(), const [
        ForceSample(timeSeconds: 0, forceKg: 0, hand: null),
        ForceSample(timeSeconds: 1 / 60, forceKg: 12.3, hand: 'left'),
      ]));

      expect(lines, contains('Session type,Max pull'));
      expect(_value(lines, 'Recorded at'), startsWith('2026-12-08T14:30:00'));
      expect(_value(lines, 'Recorded at'), matches(_localWithOffset));
      expect(lines, contains('Bouldering grade,V5 (V)'));
      expect(lines, contains('Max pull left (kg),52.3'));
      expect(lines, contains('Force samples,2'));
      expect(_value(lines, 'Text'), contains("leading '"));
      expect(_value(lines, 'Noise floor'), contains('below 5 kg'));
      final header = lines.indexOf('time_s,hand,force_kg');
      expect(lines.sublist(header + 1, header + 3),
          ['0.000,,0.0', '0.017,left,12.3']);
    });

    test('says when no force recording was stored', () async {
      final lines = _lines(await _builder.maxPull(maxPullSession(), null));
      expect(lines, contains('Force samples,Not recorded for this session'));
      expect(lines, isNot(contains('time_s,hand,force_kg')));
    });

    test('quotes notes with commas, quotes and line breaks', () async {
      final csv = await _builder
          .maxPull(maxPullSession(notes: 'Felt "fresh",\nskin ok'), const []);
      expect(csv, contains('Notes,"Felt ""fresh"",\nskin ok"\r\n'));
    });

    test('keeps text that looks like a formula as text', () async {
      for (final note in ['=1+1', '+SUM(A1)', '-bad day', '@cmd', '\tx']) {
        final lines =
            _lines(await _builder.maxPull(maxPullSession(notes: note), null));
        expect(_value(lines, 'Notes'), startsWith("'"), reason: note);
      }
      final lines =
          _lines(await _builder.maxPull(maxPullSession(notes: '-3.5'), null));
      expect(_value(lines, 'Notes'), '-3.5');
    });

    test('stays responsive for long recordings', () async {
      final samples = List.generate(
        20000,
        (i) => ForceSample(timeSeconds: i / 60, forceKg: 20, hand: 'right'),
      );
      final lines = _lines(await _builder.maxPull(maxPullSession(), samples));
      expect(lines.where((l) => l.endsWith(',right,20.0')), hasLength(20000));
    });
  });

  group('training export', () {
    test('lists reps with plan targets, and samples with rep time', () async {
      final lines = _lines(await _builder.training(
        trainingSession(),
        [breakdownRep(2, 'rest', 7), breakdownRep(1, 'work', 0)],
        {
          (1, 1): const [
            ForceSample(timeSeconds: 0.5, forceKg: 40.1, hand: 'left'),
          ],
        },
        maxes: const HandMaxes(left: 50, right: 48),
      ));

      expect(lines, contains('Target mode,% of max pull'));
      expect(lines, contains('Work reps completed,1 of 1'));
      expect(_value(lines, 'Started at'), matches(_localWithOffset));
      // Sorted by set/rep; 80 % of the 50 kg left max is 40 kg.
      final header = lines.indexWhere((l) => l.startsWith('set,set_name,rep'));
      expect(lines[header].split(',').last, 'started_at');
      expect(
          lines[header + 1],
          startsWith('1,Warm up,1,work,left,7,7.10,80.0,%,40.0,42.5,39.9,6.50,'
              'success,2026-12-08T10:00:00'));
      expect(
          lines[header + 2],
          startsWith('1,Warm up,2,rest,,3,3.00,,,,,,0.00,completed,'
              '2026-12-08T10:00:07'));
      final samples = lines.indexOf('set,rep,hand,time_s,force_kg');
      expect(lines[samples + 1], '1,1,left,0.500,40.1');
    });

    test('converts % of today\'s max pull with the supplied maxes', () async {
      final lines = _lines(await _builder.training(
          trainingSession(mode: 'percentTodaysMaxPull'),
          [breakdownRep(1, 'work', 0)],
          {},
          maxes: const HandMaxes(left: 60, right: 55)));
      final header = lines.indexWhere((l) => l.startsWith('set,set_name,rep'));
      expect(lines[header + 1],
          startsWith('1,Warm up,1,work,left,7,7.10,80.0,%,48.0,'));
    });

    test('says so when the maxes could not be determined', () async {
      final lines = _lines(await _builder.training(
          trainingSession(mode: 'percentTodaysMaxPull'),
          [breakdownRep(1, 'work', 0)],
          {},
          maxesUnavailableReason: 'database offline'));
      final header = lines.indexWhere((l) => l.startsWith('set,set_name,rep'));
      expect(lines[header + 1],
          contains(',%,unavailable (database offline),'));
    });

    test('says so when the hand max is 0 (not tested)', () async {
      final lines = _lines(await _builder.training(
          trainingSession(mode: 'percentTodaysMaxPull'),
          [breakdownRep(1, 'work', 0)],
          {},
          maxes: const HandMaxes(left: 0, right: 55)));
      final header = lines.indexWhere((l) => l.startsWith('set,set_name,rep'));
      expect(lines[header + 1], contains(',%,unavailable (no max pull of the'));
    });

    test('refuses percent targets when no maxes were supplied', () async {
      await expectLater(
        _builder.training(
            trainingSession(), [breakdownRep(1, 'work', 0)], {}),
        throwsA(isA<FormatException>()),
      );
    });

    test('refuses a rep that does not match the plan', () async {
      await expectLater(
        _builder.training(trainingSession(), [breakdownRep(1, 'rest', 0)], {}),
        throwsA(isA<FormatException>()),
      );
      await expectLater(
        _builder.training(trainingSession(), [breakdownRep(3, 'work', 0)], {}),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
