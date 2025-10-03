import 'package:powersync/powersync.dart';

const userProfilesTable = 'user_profiles';
const climbingMetricsTable = 'climbing_metrics';
const trainingDevicesTable = 'training_devices';
const trainingProfilesTable = 'training_profiles';
const maxPullSessionsTable = 'maxpull_sessions';
const sustainableSessionsTable = 'sustainable_sessions';

Schema schema = const Schema(([
  Table(userProfilesTable, [
    Column.text('user_id'),
    Column.text('name'),
    Column.text('username'),
    Column.text('profile_picture_url'),
    Column.text('date_of_birth'),
    Column.integer('onboard_complete'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    // Index to allow efficient lookup by user_id
    Index('user_id', [IndexedColumn('user_id')])
  ]),
  Table(climbingMetricsTable, [
    Column.text('user_id'),
    Column.text('gender'),
    Column.real('weight_kg'),
    Column.real('height_cm'),
    // Dual climbing grade fields
    Column.text('bouldering_scale'),
    Column.text('bouldering_grade'),
    Column.text('sport_climbing_scale'),
    Column.text('sport_climbing_grade'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    // Index to allow efficient lookup by user_id
    Index('user_id', [IndexedColumn('user_id')])
  ]),
  Table(trainingDevicesTable, [
    Column.text('user_id'),
    Column.real('size_mm'),
    Column.text('nickname'),
    Column.text('color_hex'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    // Index to allow efficient lookup by user_id
    Index('user_id', [IndexedColumn('user_id')])
  ]),
  Table(trainingProfilesTable, [
    Column.text('user_id'),
    Column.text('name'),
    Column.text('device_id'),
    Column.text('target_power_mode'),
    Column.text('repetitions_json'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    // Index to allow efficient lookup by user_id
    Index('user_id', [IndexedColumn('user_id')])
  ]),
  Table(maxPullSessionsTable, [
    Column.text('user_id'),
    Column.text('session_rating'),
    Column.text('device_id'),
    // Device snapshot fields for historical preservation
    Column.text('device_name'),
    Column.real('device_size_mm'),
    Column.text('device_color_hex'),
    Column.text('notes'),
    Column.real('current_weight'),
    Column.text('bouldering_scale'),
    Column.text('bouldering_grade'),
    Column.text('sport_climbing_scale'),
    Column.text('sport_climbing_grade'),
    Column.real('max_pull_left'),
    Column.real('max_pull_right'),
    Column.real('workload_left'),
    Column.real('workload_right'),
    Column.text('temporal_data_blob'),  // RLE+Delta+Zstd compressed temporal data, Base64 encoded (BYTEA in Supabase)
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    // Index to allow efficient lookup by user_id
    Index('user_id', [IndexedColumn('user_id')])
  ]),
  Table(sustainableSessionsTable, [
    Column.text('user_id'),
    Column.text('session_rating'),
    Column.text('device_id'),
    // Device snapshot fields for historical preservation
    Column.text('device_name'),
    Column.real('device_size_mm'),
    Column.text('device_color_hex'),
    Column.text('notes'),
    Column.real('current_weight'),
    Column.text('bouldering_scale'),
    Column.text('bouldering_grade'),
    Column.text('sport_climbing_scale'),
    Column.text('sport_climbing_grade'),
    Column.real('max_pull_left'),
    Column.real('max_pull_right'),
    Column.real('workload_left'),
    Column.real('workload_right'),
    Column.text('temporal_data_blob'),  // RLE+Delta+Zstd compressed temporal data, Base64 encoded (BYTEA in Supabase)
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    // Index to allow efficient lookup by user_id
    Index('user_id', [IndexedColumn('user_id')])
  ]),
]));
