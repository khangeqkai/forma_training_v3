import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../entities/endurance_session_entity.dart';
import '../repositories/endurance_session_repository.dart';
import '../../presentation/controllers/endurance_profile_controller.dart';
import '../../presentation/providers/max_pull_session_providers.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import '../../../climbing_metrics/presentation/providers/climbing_metrics_providers.dart';
import '../../../climbing_metrics/domain/entities/climbing_metrics_entity.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';

/// Service for saving endurance training sessions to the database
class EnduranceSessionSaveService {
  final EnduranceSessionRepository repository;
  
  EnduranceSessionSaveService(this.repository);

  /// Save completed endurance training session to database
  Future<Either<Failure, EnduranceSessionEntity>> saveEnduranceSession({
    required TrainingSessionEntity trainingSession,
    required WidgetRef ref,
    String? sessionRating,
    String? notes,
  }) async {
    try {
      
      // Get required data from providers
      final authState = ref.read(authControllerProvider);
      final userId = authState.user?.id;
      if (userId == null) {
        return const Left(DatabaseFailure('User not authenticated', 'user_not_authenticated'));
      }
      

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
            climbingMetrics = null;
          },
          (metrics) {
            climbingMetrics = metrics;
          },
        );
      } catch (e) {
        climbingMetrics = null;
      }

      // Calculate session metrics
      final sessionDuration = trainingSession.endTime != null
          ? trainingSession.endTime!.difference(trainingSession.startTime).inSeconds
          : 0;

      final totalWorkTime = trainingSession.totalWorkTimeSeconds;
      final leftEffort = double.parse(trainingSession.leftEffortTotal.toStringAsFixed(1));
      final rightEffort = double.parse(trainingSession.rightEffortTotal.toStringAsFixed(1));

      // Get max pull statistics for snapshot - directly from repository to avoid loading state
      Map<String, dynamic> maxPullSnapshot = {};
      try {
        
        // Get the repository directly to fetch fresh data
        final maxPullRepository = ref.read(maxPullSessionRepositoryProvider);
        final maxPullResult = selectedProfile.preferredDeviceId != null
            ? await maxPullRepository.getMaxPullSessionsByDevice(userId, selectedProfile.preferredDeviceId!)
            : await maxPullRepository.getMaxPullSessions(userId);

        maxPullResult.fold(
          (failure) {
            maxPullSnapshot = {
              'status': 'error', 
              'error': failure.message,
              'device_id': selectedProfile.preferredDeviceId,
              'device_specific': selectedProfile.preferredDeviceId != null,
            };
          },
          (maxPullSessions) {
            if (maxPullSessions.isEmpty) {
              maxPullSnapshot = {
                'status': 'no_data',
                'message': 'No max pull sessions found for this device',
                'device_id': selectedProfile.preferredDeviceId,
                'device_specific': selectedProfile.preferredDeviceId != null,
              };
            } else {
              // Calculate statistics from the actual sessions
              // Use the max of left and right for overall max
              final forces = maxPullSessions.map((s) => s.maxPullLeft + s.maxPullRight).toList();
              final leftForces = maxPullSessions.map((s) => s.maxPullLeft).where((f) => f > 0).toList();
              final rightForces = maxPullSessions.map((s) => s.maxPullRight).where((f) => f > 0).toList();
              
              final allTimeMax = forces.isNotEmpty ? forces.reduce((a, b) => a > b ? a : b) : 0.0;
              final averageMax = forces.isNotEmpty ? forces.reduce((a, b) => a + b) / forces.length : 0.0;
              
              // Get today's sessions for today's max
              final today = DateTime.now();
              final todaySessions = maxPullSessions.where((s) => 
                s.createdAt.year == today.year && 
                s.createdAt.month == today.month && 
                s.createdAt.day == today.day
              ).toList();
              final todaysMax = todaySessions.isNotEmpty 
                  ? todaySessions.map((s) => s.maxPullLeft + s.maxPullRight).reduce((a, b) => a > b ? a : b) 
                  : 0.0;

              maxPullSnapshot = {
                'all_time_max': allTimeMax,
                'average_max': averageMax,
                'todays_max': todaysMax,
                'left_hand_max': leftForces.isNotEmpty ? leftForces.reduce((a, b) => a > b ? a : b) : 0.0,
                'right_hand_max': rightForces.isNotEmpty ? rightForces.reduce((a, b) => a > b ? a : b) : 0.0,
                'session_count': maxPullSessions.length,
                'snapshot_date': DateTime.now().toIso8601String(),
                'device_id': selectedProfile.preferredDeviceId,
                'device_specific': selectedProfile.preferredDeviceId != null,
                'most_recent_session_date': maxPullSessions.isNotEmpty ? maxPullSessions.last.createdAt.toIso8601String() : null,
              };
              
            }
          },
        );
      } catch (e) {
        maxPullSnapshot = {
          'status': 'error', 
          'error': e.toString(),
          'device_id': selectedProfile.preferredDeviceId,
          'device_specific': selectedProfile.preferredDeviceId != null,
        };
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
        }
      }

      // Use temporal data blob that was captured during session completion
      // Endurance sessions use dual-stream compression for temporal data
      final temporalDataBlob = trainingSession.temporalDataBlob;
      if (temporalDataBlob != null) {
        debugPrint('📊 [EnduranceSessionSave] Temporal data from session: ${temporalDataBlob.length} bytes');
      } else {
        debugPrint('⚠️ [EnduranceSessionSave] No temporal data found in session');
      }

      // Validate session has completed at least one rep to satisfy database constraints
      if (totalWorkTime <= 0) {
        debugPrint('❌ [EnduranceSessionSave] Session validation failed: no completed reps (totalWorkTime: ${totalWorkTime}s)');
        return Left(ValidationFailure(
          'Complete at least one rep to save your training session.',
          'no_completed_reps'
        ));
      }

      // Create endurance session entity
      final enduranceSession = EnduranceSessionEntity(
        id: DateTime.now().millisecondsSinceEpoch.toString(), // Generate unique session ID
        userId: userId,
        sessionRating: sessionRating,
        notes: notes,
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

      // Save to repository
      final result = await repository.createEnduranceSession(enduranceSession);

      return result;
    } catch (e) {
      return Left(DatabaseFailure('Failed to save endurance session: $e', 'save_endurance_session_failed'));
    }
  }
}