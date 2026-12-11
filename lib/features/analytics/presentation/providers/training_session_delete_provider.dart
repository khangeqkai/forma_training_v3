import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/either.dart';
import '../../../../powersync.dart';
import '../analytics_strings.dart';

part 'training_session_delete_provider.g.dart';

/// Provider to delete a training session and its associated breakdown records
@riverpod
Future<Either<Failure, void>> deleteTrainingSession(
  Ref ref,
  String sessionId,
) async {
  try {
    // Use global PowerSync database instance
    await db.writeTransaction((tx) async {
      // Delete associated training_breakdown records first
      await tx.execute(
        'DELETE FROM training_breakdown WHERE session_id = ?',
        [sessionId],
      );

      // Delete the training_session
      await tx.execute(
        'DELETE FROM training_session WHERE id = ?',
        [sessionId],
      );
    });

    return const Right(null);
  } catch (e) {
    debugPrint('Training session delete failed: $e');
    return const Left(
        DatabaseFailure(AnalyticsStrings.deleteSessionFailed, 'DELETE_ERROR'));
  }
}
