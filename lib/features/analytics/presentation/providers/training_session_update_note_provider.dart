import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../powersync.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import './training_session_analytics_providers.dart';
import '../controllers/paginated_training_sessions_controller.dart';

part 'training_session_update_note_provider.g.dart';

/// Provider to update training session note
@riverpod
Future<void> updateTrainingSessionNote(
  Ref ref, {
  required String sessionId,
  required String? note,
}) async {
  final user = ref.read(currentUserProvider);
  if (user == null) {
    throw Exception('User not authenticated');
  }

  // Update the training_session table
  await db.execute(
    '''
    UPDATE training_session
    SET notes = ?, updated_at = ?
    WHERE id = ? AND user_id = ?
    ''',
    [
      note?.isNotEmpty == true ? note : null,
      DateTime.now().toIso8601String(),
      sessionId,
      user.id,
    ],
  );

  // Everything that shows the note reloads
  ref.invalidate(trainingSessionByIdProvider(sessionId));
  ref.invalidate(paginatedTrainingSessionsControllerProvider);
}
