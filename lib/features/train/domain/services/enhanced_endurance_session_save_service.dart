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

/// Endurance session save service
/// 
/// Saves endurance training sessions to the database.
/// Rep breakdowns are now handled in real-time during training,
/// so this service focuses only on the main session record.
class EnhancedEnduranceSessionSaveService {
  final EnduranceSessionRepository sessionRepository;
  
  EnhancedEnduranceSessionSaveService({
    required this.sessionRepository,
  });

  /// Save completed endurance training session 
  /// (Rep breakdowns are saved in real-time during training)
  Future<Either<Failure, EnduranceSessionEntity>> saveEnduranceSession({
    required TrainingSessionEntity trainingSession,
    required WidgetRef ref,
    String? sessionRating,
    String? notes,
  }) async {
    try {
      debugPrint('🚀 [Enhanced Save] Starting endurance session save with rep breakdown...');
      
      // Step 1: Create main endurance session (existing logic)
      final sessionResult = await _createMainSession(
        trainingSession: trainingSession,
        ref: ref,
        sessionRating: sessionRating,
        notes: notes,
      );
      
      final savedSession = sessionResult.fold(
        (failure) => null,
        (session) => session,
      );
      
      if (savedSession == null) {
        return sessionResult; // Return error from main session creation  
      }
      debugPrint('✅ [Enhanced Save] Main session saved: ${savedSession.id}');
      debugPrint('✅ [Enhanced Save] Real-time rep breakdowns already saved during training - no post-processing needed');
      
      return Right(savedSession);
    } catch (e) {
      debugPrint('❌ [Enhanced Save] Exception during enhanced save: $e');
      return Left(DatabaseFailure('Failed to save endurance session with breakdown: $e', 'save_enhanced_endurance_session_failed'));
    }
  }
  
  /// Create the main endurance session record (original logic)
  Future<Either<Failure, EnduranceSessionEntity>> _createMainSession({
    required TrainingSessionEntity trainingSession,
    required WidgetRef ref,
    String? sessionRating,
    String? notes,
  }) async {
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
    
    // Get climbing metrics directly from repository
    ClimbingMetricsEntity? climbingMetrics;
    try {
      final climbingMetricsRepository = ref.read(climbingMetricsRepositoryProvider);
      final result = await climbingMetricsRepository.getClimbingMetrics(userId);
      result.fold(
        (failure) => climbingMetrics = null,
        (metrics) => climbingMetrics = metrics,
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

    // Get max pull statistics for snapshot
    Map<String, dynamic> maxPullSnapshot = {};
    try {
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
            final forces = maxPullSessions.map((s) => s.maxPullLeft + s.maxPullRight).toList();
            final leftForces = maxPullSessions.map((s) => s.maxPullLeft).where((f) => f > 0).toList();
            final rightForces = maxPullSessions.map((s) => s.maxPullRight).where((f) => f > 0).toList();
            
            final allTimeMax = forces.isNotEmpty ? forces.reduce((a, b) => a > b ? a : b) : 0.0;
            final averageMax = forces.isNotEmpty ? forces.reduce((a, b) => a + b) / forces.length : 0.0;
            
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

    // Create endurance profile snapshot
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

    // Get training device snapshot
    Map<String, dynamic> deviceSnapshot = {};
    if (selectedProfile.preferredDeviceId != null) {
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
        };
      }
    }

    // Get user profile snapshot
    Map<String, dynamic> userProfileSnapshot = {};
    if (profileState.profile != null) {
      userProfileSnapshot['name'] = profileState.profile!.name;
      userProfileSnapshot['username'] = profileState.profile!.username;
      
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
    
    // Validate session has completed at least one rep
    if (totalWorkTime <= 0) {
      return const Left(ValidationFailure(
        'Complete at least one rep to save your training session.',
        'no_completed_reps'
      ));
    }
    
    // Create endurance session entity
    final enduranceSession = EnduranceSessionEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      timestampId: trainingSession.sessionId, // Link to rep breakdowns via timestamp ID
      sessionRating: sessionRating,
      notes: notes,
      sessionDurationSeconds: sessionDuration,
      totalWorkTimeSeconds: totalWorkTime,
      leftEffortTotal: leftEffort,
      rightEffortTotal: rightEffort,
      perRepJson: trainingSession.perRepData,
      enduranceProfileSnapshot: enduranceProfileSnapshot,
      deviceSnapshot: deviceSnapshot,
      userProfileSnapshot: userProfileSnapshot,
      maxPullSnapshot: maxPullSnapshot,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    
    return await sessionRepository.createEnduranceSession(enduranceSession);
  }
  
}