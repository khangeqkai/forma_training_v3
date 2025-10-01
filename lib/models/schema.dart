import 'package:powersync/powersync.dart';

const userProfilesTable = 'user_profiles';
const climbingMetricsTable = 'climbing_metrics';
const trainingDevicesTable = 'training_devices';
const trainingProfilesTable = 'training_profiles';
const maxPullSessionsTable = 'maxpull_sessions';
const sustainableSessionsTable = 'sustainable_sessions';
const enduranceProfilesTable = 'endurance_profiles';
const enduranceSessionsTable = 'endurance_sessions';
const enduranceBreakdownTable = 'endurance_breakdown';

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
  Table(enduranceProfilesTable, [
    Column.text('user_id'),
    Column.text('name'),
    Column.integer('work_duration_seconds'),
    Column.integer('rest_duration_seconds'),
    Column.text('sets_config_json'),
    Column.integer('rest_between_sets_seconds'),
    Column.text('target_hands'),
    Column.text('power_mode'),
    Column.text('icon_name'),
    Column.integer('is_default'),
    Column.text('preferred_device_id'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    // Index to allow efficient lookup by user_id
    Index('user_id', [IndexedColumn('user_id')])
  ]),
  Table(enduranceSessionsTable, [
    Column.text('user_id'),
    Column.text('timestamp_id'),  // Training start timestamp ID (links to endurance_breakdown.endurance_session_id)
    Column.text('session_rating'),  // Session rating (same as max pull sessions)
    Column.text('notes'),  // Session notes (same as max pull sessions)
    Column.integer('session_duration_seconds'),
    Column.integer('total_work_time_seconds'),
    // Training effort totals (force-time integral per hand)
    Column.real('left_effort_total'),
    Column.real('right_effort_total'),
    Column.text('per_rep_json'),  // JSONB stored as TEXT in SQLite
    Column.text('endurance_profile_snapshot'),  // JSONB stored as TEXT
    Column.text('device_snapshot'),  // JSONB stored as TEXT
    Column.text('user_profile_snapshot'),  // JSONB stored as TEXT
    Column.text('max_pull_snapshot'),  // JSONB stored as TEXT
    Column.text('calculated_target_values'),  // JSONB stored as TEXT
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    // Index to allow efficient lookup by user_id
    Index('user_id', [IndexedColumn('user_id')])
  ]),
  Table(enduranceBreakdownTable, [
    // Minimal schema - only essential data stored
    Column.text('user_id'),
    Column.text('endurance_session_id'),
    Column.text('hand'),
    Column.integer('set_number'),
    Column.integer('rep_in_set_number'),
    Column.text('compressed_temporal_data'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    // Minimal indexes for efficient queries
    Index('user_id', [IndexedColumn('user_id')]),
    Index('endurance_session_id', [IndexedColumn('endurance_session_id')]),
    Index('hand', [IndexedColumn('hand')]),
    Index('set_rep', [IndexedColumn('endurance_session_id'), IndexedColumn('set_number'), IndexedColumn('rep_in_set_number')])
  ]),
]));
