import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../entities/endurance_session_entity.dart';
import '../repositories/endurance_session_repository.dart';
import '../../presentation/controllers/endurance_profile_controller.dart';
import '../../presentation/providers/max_pull_data_provider.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import '../../../climbing_metrics/presentation/providers/climbing_metrics_providers.dart';
import '../../../climbing_metrics/domain/entities/climbing_metrics_entity.dart';

/// Service for saving endurance training sessions to the database
class EnduranceSessionSaveService {
  final EnduranceSessionRepository repository;
  
  EnduranceSessionSaveService(this.repository);

  /// Save completed endurance training session to database
  Future<Either<Failure, EnduranceSessionEntity>> saveEnduranceSession({
    required TrainingSessionEntity trainingSession,
    required Ref ref,
  }) async {
    try {
      debugPrint('📊 [EnduranceSessionSave] Starting session save process...');
      
      // Get required data from providers
      final authState = ref.read(authControllerProvider);
      final userId = authState.user?.id;
      if (userId == null) {
        return const Left(DatabaseFailure('User not authenticated', 'user_not_authenticated'));
      }
      
      debugPrint('📊 [EnduranceSessionSave] User ID: $userId');
      debugPrint('📊 [EnduranceSessionSave] User email: ${authState.user?.email}');

      final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
      final selectedProfile = enduranceProfileState.selectedProfile;
      if (selectedProfile == null) {
        return const Left(DatabaseFailure('No endurance profile selected', 'no_profile_selected'));
      }

      final profileState = ref.read(profileControllerProvider);
      
      // Get climbing metrics directly from repository instead of relying on controller state
      ClimbingMetricsEntity? climbingMetrics;
      try {
        final climbingMetricsRepository = ref.read(climbingMetricsRepositoryProvider);
        final result = await climbingMetricsRepository.getClimbingMetrics(userId);
        result.fold(
          (failure) {
            debugPrint('📊 [EnduranceSessionSave] Climbing metrics not found: ${failure.message}');
            climbingMetrics = null;
          },
          (metrics) {
            debugPrint('📊 [EnduranceSessionSave] Climbing metrics loaded: weight=${metrics.weightKg}kg, bouldering=${metrics.boulderingGrade}');
            climbingMetrics = metrics;
          },
        );
      } catch (e) {
        debugPrint('❌ [EnduranceSessionSave] Error loading climbing metrics: $e');
        climbingMetrics = null;
      }

      // Calculate session metrics
      final sessionDuration = trainingSession.endTime != null
          ? trainingSession.endTime!.difference(trainingSession.startTime).inSeconds
          : 0;

      final totalWorkTime = trainingSession.totalWorkTimeSeconds;
      final leftEffort = trainingSession.leftEffortTotal;
      final rightEffort = trainingSession.rightEffortTotal;

      debugPrint('📊 [EnduranceSessionSave] Session metrics:');
      debugPrint('  - Duration: ${sessionDuration}s');
      debugPrint('  - Work time: ${totalWorkTime}s');
      debugPrint('  - Left effort: ${leftEffort.toStringAsFixed(1)}');
      debugPrint('  - Right effort: ${rightEffort.toStringAsFixed(1)}');
      debugPrint('  - Per-rep data entries: ${trainingSession.perRepData.length}');

      // Get max pull statistics for snapshot
      Map<String, dynamic> maxPullSnapshot = {};
      try {
        final maxPullStatsAsync = selectedProfile.preferredDeviceId != null
            ? ref.read(maxPullStatisticsByDeviceProvider(selectedProfile.preferredDeviceId!))
            : ref.read(maxPullStatisticsProvider());

        maxPullStatsAsync.when(
          data: (maxPullStats) {
            maxPullSnapshot = {
              'all_time_max': maxPullStats.allTimeMax,
              'average_max': maxPullStats.averageMax,
              'todays_max': maxPullStats.todaysMax,
              'left_hand_max': maxPullStats.leftHandMax,
              'right_hand_max': maxPullStats.rightHandMax,
              'session_count': 1, // Simplified for now
              'max_pull_test_date': DateTime.now().toIso8601String(), // Current snapshot date
              'device_id': selectedProfile.preferredDeviceId, // Track which device these values are from
              'device_specific': selectedProfile.preferredDeviceId != null, // Flag if device-specific or general
            };
          },
          loading: () {
            maxPullSnapshot = {'status': 'loading'};
          },
          error: (error, stackTrace) {
            maxPullSnapshot = {'status': 'error', 'error': error.toString()};
          },
        );
      } catch (e) {
        maxPullSnapshot = {'status': 'error', 'error': e.toString()};
      }

      // Create snapshots for historical preservation
      final enduranceProfileSnapshot = {
        'name': selectedProfile.name,
        'target_hands': selectedProfile.targetHands.toString(),
        'power_mode': selectedProfile.powerMode.toString(),
        'sets_config': selectedProfile.setsConfig.map((set) => {
          'reps': set.reps,
          'power': set.power,
        }).toList(),
        'rest_duration_seconds': selectedProfile.restDurationSeconds,
        'rest_between_sets_seconds': selectedProfile.restBetweenSetsSeconds,
        'preferred_device_id': selectedProfile.preferredDeviceId,
      };

      // Get training device snapshot (the Forma attachment used)
      Map<String, dynamic> deviceSnapshot = {};
      if (selectedProfile.preferredDeviceId != null) {
        // Get training device from the controller
        final trainingDeviceState = ref.read(trainingDeviceControllerProvider);
        final device = trainingDeviceState.devices
            .where((d) => d.id == selectedProfile.preferredDeviceId)
            .firstOrNull;
        
        if (device != null) {
          deviceSnapshot = {
            'id': device.id,
            'nickname': device.nickname,
            'size_mm': device.sizeMm,
            'color_hex': device.colorHex,
            'is_default': device.isDefault,
            // Note: Add calibration data and firmware version when available
          };
        }
      }

      // Get complete user profile snapshot
      Map<String, dynamic> userProfileSnapshot = {};
      if (profileState.profile != null) {
        userProfileSnapshot['name'] = profileState.profile!.name;
        userProfileSnapshot['username'] = profileState.profile!.username;
        
        // Add climbing metrics if available
        if (climbingMetrics != null) {
          userProfileSnapshot.addAll({
            'current_weight': climbingMetrics!.weightKg,
            'bouldering_scale': climbingMetrics!.boulderingScale,
            'bouldering_grade': climbingMetrics!.boulderingGrade,
            'sport_climbing_scale': climbingMetrics!.sportClimbingScale,
            'sport_climbing_grade': climbingMetrics!.sportClimbingGrade,
          });
          debugPrint('📊 [EnduranceSessionSave] Added climbing metrics: weight=${climbingMetrics!.weightKg}kg, bouldering=${climbingMetrics!.boulderingGrade}');
        } else {
          debugPrint('⚠️ [EnduranceSessionSave] No climbing metrics available');
        }
      }

      // Get compressed temporal data from high-frequency data service
      Uint8List? temporalDataBlob;
      try {
        // Get temporal data from training mode controller
        final trainingController = ref.read(trainingModeControllerProvider.notifier);
        temporalDataBlob = await trainingController.getTemporalDataBlob();
        debugPrint('📊 [EnduranceSessionSave] Temporal data blob size: ${temporalDataBlob?.length ?? 0} bytes');
      } catch (e) {
        debugPrint('⚠️ [EnduranceSessionSave] Failed to get temporal data: $e');
        temporalDataBlob = null;
      }

      debugPrint('📊 [EnduranceSessionSave] Creating endurance session entity...');

      // Create endurance session entity
      final enduranceSession = EnduranceSessionEntity(
        id: DateTime.now().millisecondsSinceEpoch.toString(), // Generate unique session ID
        userId: userId,
        sessionDurationSeconds: sessionDuration,
        totalWorkTimeSeconds: totalWorkTime,
        leftEffortTotal: leftEffort,
        rightEffortTotal: rightEffort,
        perRepJson: trainingSession.perRepData, // This contains all per-rep timing and force data
        enduranceProfileSnapshot: enduranceProfileSnapshot,
        deviceSnapshot: deviceSnapshot,
        userProfileSnapshot: userProfileSnapshot,
        maxPullSnapshot: maxPullSnapshot,
        temporalDataBlob: temporalDataBlob,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      debugPrint('📊 [EnduranceSessionSave] Saving to repository...');

      // Save to repository
      final result = await repository.createEnduranceSession(enduranceSession);

      result.fold(
        (failure) => debugPrint('❌ [EnduranceSessionSave] Failed to save: ${failure.message}'),
        (savedSession) => debugPrint('✅ [EnduranceSessionSave] Successfully saved session: ${savedSession.id}'),
      );

      return result;
    } catch (e, stackTrace) {
      debugPrint('❌ [EnduranceSessionSave] Unexpected error: $e');
      debugPrint('Stack trace: $stackTrace');
      return Left(DatabaseFailure('Failed to save endurance session: $e', 'save_endurance_session_failed'));
    }
  }
}