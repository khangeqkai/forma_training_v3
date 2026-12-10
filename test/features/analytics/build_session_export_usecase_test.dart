import 'package:forma_training/features/train/domain/services/target_load_resolver.dart';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:forma_training/features/analytics/domain/services/export_cancellation.dart';
import 'package:forma_training/features/analytics/domain/services/force_sample_blob_decoder.dart';
import 'package:forma_training/features/analytics/domain/usecases/build_session_export_usecase.dart';
import 'package:forma_training/features/device/domain/entities/training_session_entity.dart'
    show HandSelection;
import 'package:forma_training/features/train/domain/services/rle_delta_compression_service.dart';

import 'session_export_fixtures.dart';

Future<Uint8List?> _noZstd(Uint8List _) =>
    throw StateError('fixtures are stored without Zstd');

const _usecase = BuildSessionExportUseCase(
  decoder: ForceSampleBlobDecoder(zstdDecompress: _noZstd),
);

Future<Uint8List> _recording(int samples) async =>
    (await RleDeltaCompressionService.compress(forceData: [
      for (var i = 0; i < samples; i++) (30.0, HandSelection.left),
    ]))!;

String _text(List<int> bytes) => utf8.decode(bytes);

void main() {
  test('max pull: names the file by local date and includes samples', () async {
    final file =
        await _usecase.maxPull(maxPullSession(blob: await _recording(12)));

    expect(file.fileName, 'forma_max-pull_2026-12-08_14-30.csv');
    expect(file.mimeType, 'text/csv');
    expect(_text(file.bytes), contains('Force samples,12'));
  });

  test('max pull: refuses a recording stored in a damaged form', () async {
    await expectLater(
      _usecase.maxPull(maxPullSession(unreadable: true)),
      throwsA(isA<FormatException>()
          .having((e) => e.message, 'message', contains('damaged'))),
    );
  });

  test('training: names the file after the plan and keys samples by rep',
      () async {
    final file = await _usecase.training(
      trainingSession(name: 'Max Hangs: 7/3!'),
      [
        breakdownRep(1, 'work', 0, blob: await _recording(5)),
        breakdownRep(2, 'rest', 7),
      ],
      maxes: const HandMaxes(left: 50, right: 48),
    );

    expect(file.fileName, 'forma_training_max-hangs-7-3_2026-12-08_10-00.csv');
    final rows =
        _text(file.bytes).split('\r\n').where((l) => l.startsWith('1,1,left,'));
    expect(rows, hasLength(5));
  });

  test('training: leaves the plan out of the name when none of it is usable',
      () async {
    final file = await _usecase.training(trainingSession(name: '训练'), const []);
    expect(file.fileName, 'forma_training_2026-12-08_10-00.csv');
  });

  test('training: cuts a long plan name to 40 characters', () async {
    final file = await _usecase
        .training(trainingSession(name: 'Very long plan ' * 20), const []);
    final slug = file.fileName
        .substring('forma_training_'.length)
        .replaceFirst('_2026-12-08_10-00.csv', '');
    expect(slug.length, lessThanOrEqualTo(40));
    expect(slug, startsWith('very-long-plan-very-long-plan'));
    expect(slug, isNot(endsWith('-')));
  });

  test('writes ASCII digits whatever the app locale', () async {
    final previous = Intl.defaultLocale;
    Intl.defaultLocale = 'ar_EG';
    addTearDown(() => Intl.defaultLocale = previous);

    final file = await _usecase.maxPull(maxPullSession());
    expect(file.fileName, 'forma_max-pull_2026-12-08_14-30.csv');
    expect(_text(file.bytes), contains('Recorded at,2026-12-08T14:30:00'));
  });

  test('training: refuses a rep whose stored text was unreadable', () async {
    await expectLater(
      _usecase.training(trainingSession(), [
        breakdownRep(1, 'work', 0).copyWith(temporalBlobUnreadable: true),
      ]),
      throwsA(isA<FormatException>().having((e) => e.message, 'message',
          'Force data for set 1 rep 1 is stored in a damaged form')),
    );
  });

  test('stops when cancelled', () async {
    final cancellation = ExportCancellation()..cancel();
    await expectLater(
      _usecase.training(
        trainingSession(),
        [breakdownRep(1, 'work', 0, blob: await _recording(5))],
        cancellation: cancellation,
      ),
      throwsA(isA<ExportCancelledException>()),
    );
  });

  test('training: says which rep holds damaged force data', () async {
    await expectLater(
      _usecase.training(trainingSession(), [
        breakdownRep(1, 'work', 0, blob: Uint8List.fromList([0x01, 0x80])),
      ]),
      throwsA(isA<FormatException>().having((e) => e.message, 'message',
          startsWith('Force data for set 1 rep 1'))),
    );
  });
}
