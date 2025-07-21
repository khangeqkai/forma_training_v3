import 'package:powersync/powersync.dart';

const userProfilesTable = 'user_profiles';

Schema schema = const Schema(([
  Table(userProfilesTable, [
    Column.text('user_id'),
    Column.text('name'),
    Column.text('date_of_birth'),
    Column.text('gender'),
    Column.real('weight_kg'),
    Column.real('height_cm'),
    // Dual climbing grade fields
    Column.text('bouldering_scale'),
    Column.text('bouldering_grade'),
    Column.text('sport_climbing_scale'),
    Column.text('sport_climbing_grade'),
    Column.integer('onboard_complete'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    // Index to allow efficient lookup by user_id
    Index('user_id', [IndexedColumn('user_id')])
  ]),
]));
