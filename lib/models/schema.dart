import 'package:powersync/powersync.dart';
import 'package:powersync_attachments_helper/powersync_attachments_helper.dart';

const todosTable = 'todos';

const userProfilesTable = 'user_profiles';

Schema schema = Schema(([
  const Table(todosTable, [
    Column.text('list_id'),
    Column.text('photo_id'),
    Column.text('created_at'),
    Column.text('completed_at'),
    Column.text('description'),
    Column.integer('completed'),
    Column.text('created_by'),
    Column.text('completed_by'),
  ], indexes: [
    // Index to allow efficient lookup within a list
    Index('list', [IndexedColumn('list_id')])
  ]),
  const Table('lists', [
    Column.text('created_at'),
    Column.text('name'),
    Column.text('owner_id')
  ]),
  const Table(userProfilesTable, [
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
  AttachmentsQueueTable(
      attachmentsQueueTableName: defaultAttachmentsQueueTableName)
]));
