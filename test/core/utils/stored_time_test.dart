import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/utils/stored_time.dart';

void main() {
  group('parseUtcInstant', () {
    final expected = DateTime.utc(2026, 12, 8, 4, 30).toLocal();

    test('reads the SQLite datetime() form as UTC', () {
      final parsed = StoredTime.parseUtcInstant('2026-12-08 04:30:00');
      expect(parsed, expected);
      expect(parsed.isUtc, isFalse);
    });

    test('reads the synced form with Z as the same instant', () {
      expect(StoredTime.parseUtcInstant('2026-12-08 04:30:00.000Z'), expected);
    });

    test('reads what formatUtcInstant writes', () {
      final written = StoredTime.formatUtcInstant(expected);
      expect(written.endsWith('Z'), isTrue);
      expect(StoredTime.parseUtcInstant(written), expected);
    });
  });

  group('parseWallClock', () {
    final expected = DateTime(2026, 12, 8, 15, 30);

    test('keeps the digits of a local time with no zone', () {
      expect(StoredTime.parseWallClock('2026-12-08T15:30:00.000'), expected);
    });

    test('ignores the Z the server adds after a sync', () {
      final parsed = StoredTime.parseWallClock('2026-12-08 15:30:00.000Z');
      expect(parsed, expected);
      expect(parsed.isUtc, isFalse);
    });

    test('ignores a numeric offset', () {
      expect(StoredTime.parseWallClock('2026-12-08 15:30:00+00:00'), expected);
    });

    test('does not mistake the date for an offset', () {
      expect(StoredTime.parseWallClock('2026-12-08'), DateTime(2026, 12, 8));
    });
  });
}
