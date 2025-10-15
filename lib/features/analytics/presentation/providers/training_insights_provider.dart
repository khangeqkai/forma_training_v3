import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/training_insights_entity.dart';
import '../../domain/services/training_adherence_calculator_service.dart';
import 'training_session_analytics_providers.dart';

part 'training_insights_provider.g.dart';

/// Provider to calculate comprehensive training insights for a session
@riverpod
Future<TrainingInsightsEntity?> trainingInsights(
  Ref ref,
  String sessionId,
) async {
  // Get session data
  final session = await ref.watch(trainingSessionByIdProvider(sessionId).future);
  if (session == null) return null;

  // Get breakdown data
  final breakdowns = await ref.watch(trainingBreakdownBySessionProvider(sessionId).future);
  if (breakdowns.isEmpty) return null;

  // Initialize calculator services
  final adherenceCalc = TrainingAdherenceCalculatorService();

  // Calculate adherence metrics
  final overallAdherence = adherenceCalc.calculateOverallAdherence(breakdowns);
  final adherenceRating = adherenceCalc.getAdherenceRating(overallAdherence);
  final avgTargetForce = adherenceCalc.calculateAverageTargetForce(
    session.trainingProfileSnapshot,
    maxLeftKg: session.deviceSnapshot?.maxLeftKg,
    maxRightKg: session.deviceSnapshot?.maxRightKg,
  );
  final avgActualForce = adherenceCalc.calculateAverageActualForce(breakdowns);
  final maxActualForce = adherenceCalc.calculateMaximumActualForce(breakdowns);

  // Find best and worst reps
  final bestRep = adherenceCalc.findBestRep(breakdowns);
  final challengingRep = adherenceCalc.findMostChallengingRep(breakdowns);

  return TrainingInsightsEntity(
    overallAdherencePct: overallAdherence,
    adherenceRating: adherenceRating,
    averageTargetForce: avgTargetForce,
    averageActualForce: avgActualForce,
    maximumActualForce: maxActualForce,
    bestRep: bestRep,
    mostChallengingRep: challengingRep,
  );
}
