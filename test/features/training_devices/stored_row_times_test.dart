import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/profile/data/models/user_profile_model.dart';
import 'package:forma_training/features/training_devices/data/models/training_device_model.dart';
import 'package:powersync/sqlite3_common.dart' as sqlite;

/// Profile and device rows hold UTC instants: SQLite `datetime()` writes
/// them with no zone marker, and a sync brings them back with `Z`. Both
/// forms read as the same moment.
sqlite.Row _row(Map<String, Object?> values) =>
    sqlite.ResultSet(values.keys.toList(), null, [values.values.toList()])
        .first;

final _instant = DateTime.utc(2026, 12, 10, 20);

void main() {
  for (final stored in ['2026-12-10 20:00:00', '2026-12-10 20:00:00.000Z']) {
    test('a device row read from "$stored" is that UTC moment', () {
      final device = TrainingDeviceModelX.fromRow(_row({
        'id': 'd',
        'user_id': 'u',
        'size_mm': 20,
        'nickname': 'Edge',
        'color_hex': '#FF6B35',
        'created_at': stored,
        'updated_at': stored,
      }));
      expect(device.createdAt.isAtSameMomentAs(_instant), isTrue);
      expect(device.updatedAt.isAtSameMomentAs(_instant), isTrue);
    });

    test('a profile row read from "$stored" is that UTC moment', () {
      final profile = UserProfileModelX.fromRow(_row({
        'id': 'p',
        'user_id': 'u',
        'name': 'Name',
        'username': null,
        'profile_picture_url': null,
        'date_of_birth': '1990-01-01',
        'onboard_complete': 1,
        'created_at': stored,
        'updated_at': stored,
      }));
      expect(profile.createdAt.isAtSameMomentAs(_instant), isTrue);
      expect(profile.updatedAt.isAtSameMomentAs(_instant), isTrue);
    });
  }
}
