import 'package:powersync/powersync.dart';

const userProfilesTable = 'user_profiles';
const climbingMetricsTable = 'climbing_metrics';
const trainingDevicesTable = 'training_devices';
const trainingProfilesTable = 'training_profiles';
const maxPullSessionsTable = 'maxpull_sessions';
const sustainableSessionsTable = 'sustainable_sessions';

// Training session tables
const trainingBreakdownLocalTable = 'training_breakdown_local';
const trainingSessionTable = 'training_session';
const trainingBreakdownTable = 'training_breakdown';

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
    Column.text('sets_json'),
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

  // Local-only temporary breakdown data (NOT synced to Supabase)
  // PowerSync automatically adds 'id' column for local-only tables
  Table.localOnly(trainingBreakdownLocalTable, [
    Column.text('session_temp_id'),
    Column.integer('set_index'),
    Column.integer('rep_index'),
    Column.text('rep_type'),  // 'work' or 'rest'
    Column.real('actual_duration_seconds'),  // 1 decimal precision (e.g., 5.3s)
    Column.real('actual_max_force'),  // NULL for rest reps
    Column.real('actual_avg_force'),  // NULL for rest reps
    Column.real('time_above_target_seconds'),  // 1 decimal precision (e.g., 3.2s), 0 for rest reps
    Column.text('rep_outcome'),  // work: 'success'/'failed_low_force'/'skipped', rest: 'completed'/'skipped'
    Column.text('temporal_blob_data'),  // empty string for rest reps
    Column.text('started_at'),
    Column.text('completed_at'),
    Column.text('created_at'),
  ], indexes: [
    Index('session_temp', [IndexedColumn('session_temp_id')]),
  ]),

  // Synced training session summary
  // PowerSync auto-generates 'id' column - provide UUID on INSERT but don't define in schema
  Table(trainingSessionTable, [
    Column.text('user_id'),
    Column.text('training_profile_snapshot'),  // Compact JSON: {n, d, m, s}
    Column.text('session_rating'),
    Column.text('device_snapshot'),  // Array: [device_id, name, size_mm, color_hex]
    Column.text('notes'),
    Column.text('climbing_metrics_snapshot'),  // Array: [weight_kg, bouldering_scale, bouldering_grade, sport_climbing_scale, sport_climbing_grade]
    Column.text('completion_map'),  // Nested array: [[1,1,0,1], [1,1,1,1], ...] where 1=success/completed, 0=failed/skipped (can derive completed_reps and completed_sets from this)
    Column.real('actual_duration_seconds'),  // 1 decimal precision (e.g., 45.3s)
    Column.integer('all_reps_completed'),
    Column.text('started_at'),
    Column.text('completed_at'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    Index('user', [IndexedColumn('user_id')]),
    Index('completed', [IndexedColumn('completed_at')]),
  ]),

  // Synced training breakdown (per-rep data)
  // PowerSync auto-generates 'id' column - provide UUID on INSERT but don't define in schema
  Table(trainingBreakdownTable, [
    Column.text('user_id'),
    Column.text('session_id'),
    Column.integer('set_index'),
    Column.integer('rep_index'),
    Column.text('rep_type'),  // 'work' or 'rest'
    Column.real('actual_duration_seconds'),  // 1 decimal precision (e.g., 5.3s)
    Column.real('actual_max_force'),  // NULL for rest reps
    Column.real('actual_avg_force'),  // NULL for rest reps
    Column.real('time_above_target_seconds'),  // 1 decimal precision (e.g., 3.2s), 0 for rest reps
    Column.text('rep_outcome'),  // work: 'success'/'failed_low_force'/'skipped', rest: 'completed'/'skipped'
    Column.text('temporal_blob_data'),  // empty string for rest reps
    Column.text('started_at'),
    Column.text('completed_at'),
    Column.text('created_at'),
  ], indexes: [
    Index('user', [IndexedColumn('user_id')]),
    Index('session', [IndexedColumn('session_id')]),
    Index('set_rep', [IndexedColumn('session_id'), IndexedColumn('set_index'), IndexedColumn('rep_index')]),
  ]),
]));
