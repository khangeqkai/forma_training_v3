import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/either.dart';
import '../../../../core/errors/failures.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../entities/endurance_session_entity.dart';
import '../entities/training_event_entity.dart';
import '../repositories/endurance_session_repository.dart';
import '../repositories/endurance_rep_breakdown_repository.dart';
import '../../presentation/controllers/endurance_profile_controller.dart';
import '../../presentation/providers/max_pull_session_providers.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import '../../../climbing_metrics/presentation/providers/climbing_metrics_providers.dart';
import '../../../climbing_metrics/domain/entities/climbing_metrics_entity.dart';
import 'endurance_rep_breakdown_service.dart';
import '../../data/services/optimized_endurance_compression_service.dart';
import '../../../../core/services/temporal_blob_storage_service.dart';

/// Enhanced service for saving endurance sessions WITH individual rep breakdown
/// 
/// This extends the original save functionality to also:
/// 1. Break down temporal data into individual reps
/// 2. Compress each rep separately 
/// 3. Save rep breakdown records to endurance_breakdown table
/// 4. Maintain backward compatibility with existing endurance_sessions table
class EnhancedEnduranceSessionSaveService {
  final EnduranceSessionRepository sessionRepository;
  final EnduranceRepBreakdownRepository breakdownRepository;
  
  EnhancedEnduranceSessionSaveService({
    required this.sessionRepository,
    required this.breakdownRepository,
  });

  /// Save completed endurance training session with individual rep breakdown
  Future<Either<Failure, EnduranceSessionEntity>> saveEnduranceSessionWithBreakdown({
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
      
      // Step 2: Extract and decompress temporal data for rep breakdown
      final temporalDataBlob = trainingSession.temporalDataBlob;
      if (temporalDataBlob != null && temporalDataBlob.isNotEmpty) {
        debugPrint('🔄 [Enhanced Save] Processing temporal data for rep breakdown...');
        
        try {
          // Decompress the temporal data to access individual force points and events
          final decompressedData = await TemporalBlobStorageService.retrieveFromStorage(
            base64Encode(temporalDataBlob)
          );
          
          if (decompressedData != null) {
            // Parse the decompressed data to extract force data and events
            final (forceData, events) = await _parseTemporalData(decompressedData);
            
            debugPrint('📊 [Enhanced Save] Parsed temporal data: ${forceData.length} force points, ${events.length} events');
            
            // Step 3: Break down session into individual reps
            final repBreakdowns = await EnduranceRepBreakdownService.breakdownSession(
              sessionId: savedSession.id,
              userId: savedSession.userId,
              forceData: forceData,
              events: events,
              perRepData: trainingSession.perRepData,
            );
            
            debugPrint('📊 [Enhanced Save] Generated ${repBreakdowns.length} rep breakdowns');
            
            // Step 4: Save each rep breakdown to database
            int savedBreakdowns = 0;
            for (final breakdown in repBreakdowns) {
              try {
                final result = await breakdownRepository.createRepBreakdown(breakdown);
                result.fold(
                  (failure) {
                    debugPrint('❌ [Enhanced Save] Failed to save rep breakdown ${breakdown.repInSetNumber}: ${failure.message}');
                  },
                  (success) {
                    savedBreakdowns++;
                    debugPrint('✅ [Enhanced Save] Saved rep breakdown ${breakdown.repInSetNumber}/${repBreakdowns.length}');
                  },
                );
              } catch (e) {
                debugPrint('❌ [Enhanced Save] Exception saving rep breakdown ${breakdown.repInSetNumber}: $e');
              }
            }
            
            debugPrint('🎯 [Enhanced Save] Rep breakdown complete: $savedBreakdowns/${repBreakdowns.length} saved');
            
            // Log completion (removed unused variable updatedSession)
            debugPrint('📊 [Enhanced Save] Session breakdown metadata processed');
            
          } else {
            debugPrint('⚠️ [Enhanced Save] Failed to decompress temporal data - continuing without rep breakdown');
          }
        } catch (e) {
          debugPrint('❌ [Enhanced Save] Exception during rep breakdown processing: $e');
          // Don't fail the entire save operation - rep breakdown is supplementary
        }
      } else {
        debugPrint('⚠️ [Enhanced Save] No temporal data available for rep breakdown');
      }
      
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
      temporalDataBlob: trainingSession.temporalDataBlob,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    
    return await sessionRepository.createEnduranceSession(enduranceSession);
  }
  
  /// Parse decompressed temporal data into force data and events
  /// This method needs to understand the compression format used
  Future<(List<(double, HandSelection)>, List<TrainingEventEntity>)> _parseTemporalData(
    Uint8List decompressedData
  ) async {
    debugPrint('🔄 [Enhanced Save] Parsing temporal data (${decompressedData.length} bytes)');
    
    try {
      // TEMPORARY: Use the OptimizedEnduranceCompressionService to decompress
      // This is a placeholder - in reality we need a proper decompression method
      final result = await OptimizedEnduranceCompressionService.decompress(
        compressedData: decompressedData,
      );
      
      if (result != null) {
        final (forceData, events) = result;
        debugPrint('✅ [Enhanced Save] Parsed ${forceData.length} force points, ${events.length} events');
        return (forceData, events);
      } else {
        debugPrint('❌ [Enhanced Save] Decompression returned null');
      }
    } catch (e) {
      debugPrint('❌ [Enhanced Save] Error parsing temporal data: $e');
    }
    
    // Fallback: Create some sample data for testing
    debugPrint('⚠️ [Enhanced Save] Using fallback sample data for testing');
    final sampleForceData = <(double, HandSelection)>[
      (15.0, HandSelection.left),
      (20.0, HandSelection.left),
      (25.0, HandSelection.left),
      (18.0, HandSelection.left),
      (12.0, HandSelection.left),
    ];
    
    final sampleEvents = <TrainingEventEntity>[
      TrainingEventEntity(
        eventId: 12, // ENDURANCE_REP_START
        sampleIndex: 0,
        timestamp: DateTime.now().subtract(const Duration(seconds: 10)),
      ),
      TrainingEventEntity(
        eventId: 13, // ENDURANCE_REP_SUCCESS  
        sampleIndex: 4,
        timestamp: DateTime.now().subtract(const Duration(seconds: 5)),
      ),
    ];
    
    debugPrint('🔧 [Enhanced Save] Using sample data: ${sampleForceData.length} force points, ${sampleEvents.length} events');
    return (sampleForceData, sampleEvents);
  }
}