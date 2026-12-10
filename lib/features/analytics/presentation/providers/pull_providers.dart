import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/pull_entity.dart';
import '../../domain/services/pull_detection_service.dart';
import 'temporal_data_providers.dart';

part 'pull_providers.g.dart';

/// Provider that detects and returns all pulls from a session's temporal data
/// Uses the temporal data blob hash as the key for caching
/// Note: This provider returns base pulls without window-dependent calculations.
/// Window-dependent metrics (sustainable force) are calculated on-demand by widgets.
@riverpod
Future<List<PullEntity>> detectedPulls(Ref ref, String sessionId) async {
  // Get the temporal data for this session
  final temporalData = await ref.watch(temporalDataProvider(sessionId).future);

  // Detect all pulls from the temporal data
  final pulls = PullDetectionService.detectPulls(temporalData);

  return pulls;
}

/// Provider for the current pull summary statistics
@riverpod
Map<String, dynamic> pullsSummary(Ref ref, List<PullEntity> pulls) {
  return PullDetectionService.getPullsSummary(pulls);
}
