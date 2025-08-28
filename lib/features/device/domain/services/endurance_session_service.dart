import 'package:flutter/foundation.dart';
import '../entities/training_session_entity.dart';
import '../../../train/domain/entities/endurance_profile_entity.dart';
import '../../../train/domain/services/endurance_target_calculation_service.dart';
import '../../../train/domain/services/max_pull_statistics_service.dart';
import 'dart:math' as math;

/// Service for managing endurance training session logic
class EnduranceSessionService {
  final EnduranceTargetCalculationService _targetCalculationService = EnduranceTargetCalculationService();
  /// Initialize endurance session progress based on profile configuration
  TrainingSessionEntity initializeEnduranceSession({
    required TrainingSessionEntity session,
    required EnduranceProfileEntity profile,
  }) {
    // Get reps for the first set
    final firstSetReps = profile.setsConfig.isNotEmpty 
        ? profile.setsConfig.first.reps 
        : 12;
    
    // Initialize progress for hands based on target hands configuration
    int leftCurrentSet, leftCurrentRep, leftTotalSets, leftTotalRepsInCurrentSet;
    int rightCurrentSet, rightCurrentRep, rightTotalSets, rightTotalRepsInCurrentSet;
    
    switch (profile.targetHands) {
      case TargetHands.left:
        // Only left hand is active - start at rep 1 of set 1
        leftCurrentSet = 1;
        leftCurrentRep = 1; // Start at rep 1 (user needs to complete this rep)
        leftTotalSets = profile.sets;
        leftTotalRepsInCurrentSet = firstSetReps;
        // Right hand inactive
        rightCurrentSet = 0;
        rightCurrentRep = 0;
        rightTotalSets = 0;
        rightTotalRepsInCurrentSet = 0;
        break;
      case TargetHands.right:
        // Only right hand is active - start at rep 1 of set 1
        rightCurrentSet = 1;
        rightCurrentRep = 1; // Start at rep 1 (user needs to complete this rep)
        rightTotalSets = profile.sets;
        rightTotalRepsInCurrentSet = firstSetReps;
        // Left hand inactive
        leftCurrentSet = 0;
        leftCurrentRep = 0;
        leftTotalSets = 0;
        leftTotalRepsInCurrentSet = 0;
        break;
      case TargetHands.both:
        // Both hands are active - start at rep 1 of set 1
        leftCurrentSet = 1;
        leftCurrentRep = 1; // Start at rep 1 (user needs to complete this rep)
        leftTotalSets = profile.sets;
        leftTotalRepsInCurrentSet = firstSetReps;
        rightCurrentSet = 1;
        rightCurrentRep = 1; // Start at rep 1 (user needs to complete this rep)
        rightTotalSets = profile.sets;
        rightTotalRepsInCurrentSet = firstSetReps;
        break;
    }
    
    return session.copyWith(
      leftCurrentSet: leftCurrentSet,
      leftCurrentRep: leftCurrentRep,
      leftTotalSets: leftTotalSets,
      leftTotalRepsInCurrentSet: leftTotalRepsInCurrentSet,
      rightCurrentSet: rightCurrentSet,
      rightCurrentRep: rightCurrentRep,
      rightTotalSets: rightTotalSets,
      rightTotalRepsInCurrentSet: rightTotalRepsInCurrentSet,
    );
  }

  /// Get initial hand selection for endurance training
  HandSelection getInitialHandSelection(TargetHands targetHands) {
    switch (targetHands) {
      case TargetHands.left:
        return HandSelection.left;
      case TargetHands.right:
        return HandSelection.right;
      case TargetHands.both:
        // For both hands mode, always start with right hand
        return HandSelection.right;
    }
  }

  /// Complete a rep for endurance training with data collection
  EnduranceRepResult completeEnduranceRepWithDataCollection({
    required TrainingSessionEntity session,
    required EnduranceProfileEntity profile,
    required HandSelection currentHand,
    required MaxPullStatistics? maxPullStats,
    required bool isCompleted, // true = completed, false = failed
  }) {
    // First collect data if we have timing information
    TrainingSessionEntity updatedSession = session;
    
    if (session.currentRepStartTime != null) {
      // Calculate target force and power percentage for current rep
      final currentSet = currentHand == HandSelection.left ? session.leftCurrentSet : session.rightCurrentSet;
      
      final targetForce = _targetCalculationService.calculateTargetPower(
        profile: profile,
        currentSet: currentSet,
        maxPullStats: maxPullStats,
        specificHand: profile.targetHands == TargetHands.both ? currentHand.toTargetHands() : null,
      );
      
      final powerPercentage = _getPowerPercentageForSet(profile, currentSet);
      
      if (targetForce != null) {
        // Collect rep data with force metrics
        updatedSession = completeRepWithData(
          session: updatedSession,
          hand: currentHand,
          setNumber: currentSet,
          repNumber: currentHand == HandSelection.left ? session.leftCurrentRep : session.rightCurrentRep,
          isCompleted: isCompleted,
          targetForceKg: targetForce,
          targetPowerPercentage: powerPercentage,
          tolerancePercentage: 10.0, // ±10% tolerance as used in target calculation
        );
        
        debugPrint('📊 [EnduranceSessionService] Data collected for rep completion');
      } else {
        debugPrint('⚠️ [EnduranceSessionService] Could not calculate target force - skipping data collection');
      }
    } else {
      debugPrint('⚠️ [EnduranceSessionService] No rep start time - skipping data collection');
    }
    
    // Now complete the rep progression using existing logic
    return completeEnduranceRep(
      session: updatedSession,
      profile: profile,
      currentHand: currentHand,
    );
  }

  /// Complete a rep for endurance training and return updated session and hand selection
  EnduranceRepResult completeEnduranceRep({
    required TrainingSessionEntity session,
    required EnduranceProfileEntity profile,
    required HandSelection currentHand,
  }) {
    EnduranceRepResult result;
    
    switch (profile.targetHands) {
      case TargetHands.left:
        final updatedSession = _completeRepForHand(session, profile, HandSelection.left);
        result = EnduranceRepResult(session: updatedSession, newHand: currentHand);
        break;
      case TargetHands.right:
        final updatedSession = _completeRepForHand(session, profile, HandSelection.right);
        result = EnduranceRepResult(session: updatedSession, newHand: currentHand);
        break;
      case TargetHands.both:
        result = _completeRepForBothHands(session, profile, currentHand);
        break;
    }
    
    // Check if training is completed after this rep
    final isCompleted = isEnduranceTrainingCompleted(
      session: result.session,
      profile: profile,
    );
    
    return EnduranceRepResult(
      session: result.session,
      newHand: result.newHand,
      isCompleted: isCompleted,
    );
  }

  /// Mark current rep as failed - rep will be skipped and user progresses to next rep
  EnduranceRepResult failCurrentRep({
    required TrainingSessionEntity session,
    required EnduranceProfileEntity profile,
    required HandSelection currentHand,
  }) {
    // Mark the rep as failed in session
    var updatedSession = session.copyWith(isCurrentRepFailed: true);
    
    // Increment failed rep counter based on current hand
    switch (profile.targetHands) {
      case TargetHands.left:
        updatedSession = updatedSession.copyWith(
          leftFailedReps: updatedSession.leftFailedReps + 1,
        );
        break;
      case TargetHands.right:
        updatedSession = updatedSession.copyWith(
          rightFailedReps: updatedSession.rightFailedReps + 1,
        );
        break;
      case TargetHands.both:
        if (currentHand == HandSelection.left) {
          updatedSession = updatedSession.copyWith(
            leftFailedReps: updatedSession.leftFailedReps + 1,
          );
        } else if (currentHand == HandSelection.right) {
          updatedSession = updatedSession.copyWith(
            rightFailedReps: updatedSession.rightFailedReps + 1,
          );
        }
        break;
    }
    
    // IMPORTANT: This only marks the rep as failed and increments failed counter
    // UI layer handles progression to next rep via completeEnduranceRep()
    
    // Check if training is completed (it shouldn't be, but just in case)
    final isCompleted = isEnduranceTrainingCompleted(
      session: updatedSession,
      profile: profile,
    );
    
    // Reset the failed flag and return current state
    // UI layer will handle rep progression via completeEnduranceRep()
    return EnduranceRepResult(
      session: updatedSession.copyWith(isCurrentRepFailed: false),
      newHand: currentHand,
      isCompleted: isCompleted,
    );
  }

  /// Mark current rep as failed with data collection
  EnduranceRepResult failCurrentRepWithDataCollection({
    required TrainingSessionEntity session,
    required EnduranceProfileEntity profile,
    required HandSelection currentHand,
    required MaxPullStatistics? maxPullStats,
  }) {
    // First collect data if we have timing information
    TrainingSessionEntity updatedSession = session;
    
    if (session.currentRepStartTime != null) {
      // Calculate target force and power percentage for current rep
      final currentSet = currentHand == HandSelection.left ? session.leftCurrentSet : session.rightCurrentSet;
      
      final targetForce = _targetCalculationService.calculateTargetPower(
        profile: profile,
        currentSet: currentSet,
        maxPullStats: maxPullStats,
        specificHand: profile.targetHands == TargetHands.both ? currentHand.toTargetHands() : null,
      );
      
      final powerPercentage = _getPowerPercentageForSet(profile, currentSet);
      
      if (targetForce != null) {
        // Collect rep data with force metrics (marked as failed)
        updatedSession = completeRepWithData(
          session: updatedSession,
          hand: currentHand,
          setNumber: currentSet,
          repNumber: currentHand == HandSelection.left ? session.leftCurrentRep : session.rightCurrentRep,
          isCompleted: false, // This is a failed rep
          targetForceKg: targetForce,
          targetPowerPercentage: powerPercentage,
          tolerancePercentage: 10.0, // ±10% tolerance as used in target calculation
        );
        
        debugPrint('📊 [EnduranceSessionService] Data collected for failed rep');
      } else {
        debugPrint('⚠️ [EnduranceSessionService] Could not calculate target force for failed rep');
      }
    } else {
      debugPrint('⚠️ [EnduranceSessionService] No rep start time for failed rep - creating minimal skip record');
      
      // For skipped reps without timing, still record them with minimal data
      final currentSet = currentHand == HandSelection.left ? session.leftCurrentSet : session.rightCurrentSet;
      final repNumber = currentHand == HandSelection.left ? session.leftCurrentRep : session.rightCurrentRep;
      
      // Calculate target force for the skipped rep
      final targetForce = _targetCalculationService.calculateTargetPower(
        profile: profile,
        currentSet: currentSet,
        maxPullStats: maxPullStats,
        specificHand: profile.targetHands == TargetHands.both ? currentHand.toTargetHands() : null,
      );
      
      final powerPercentage = _getPowerPercentageForSet(profile, currentSet);
      
      // Create minimal skip record (no timing data available)
      final handKey = currentHand == HandSelection.left ? 'left_hand' : 'right_hand';
      final setKey = 'set_$currentSet';
      final repKey = 'rep_$repNumber';
      
      // Get existing per-rep data or create new structure
      Map<String, dynamic> perRepData = Map<String, dynamic>.from(updatedSession.perRepData);
      
      // Ensure hand structure exists
      if (!perRepData.containsKey(handKey)) {
        perRepData[handKey] = <String, dynamic>{};
      }
      Map<String, dynamic> handData = Map<String, dynamic>.from(perRepData[handKey] as Map<String, dynamic>);
      
      // Ensure set structure exists
      if (!handData.containsKey(setKey)) {
        handData[setKey] = <String, dynamic>{};
      }
      Map<String, dynamic> setData = Map<String, dynamic>.from(handData[setKey] as Map<String, dynamic>);
      
      // Create minimal skip record for rep
      setData[repKey] = {
        'status': 'failed',
        'time_seconds': 0.0, // No timing data available
        'target_force_kg': targetForce != null ? double.parse(targetForce.toStringAsFixed(1)) : 0.0,
        'average_force_kg': 0.0, // No force data collected
        'peak_force_kg': 0.0, // No force data collected
        'time_in_target_zone_seconds': 0.0, // Never reached target
        'zone_exits_count': 0, // Never entered zone
        'target_power_percentage': powerPercentage,
        'force_std_dev_in_zone': 0.0, // No data
        'skip_reason': 'skipped_before_start', // Mark as skipped without attempt
      };
      
      // Update nested structures
      handData[setKey] = setData;
      perRepData[handKey] = handData;
      
      // Update session with skip record
      updatedSession = updatedSession.copyWith(perRepData: perRepData);
      
      debugPrint('📊 [EnduranceSessionService] Skip record created: $handKey $setKey $repKey');
    }
    
    // Now mark the rep as failed using existing logic
    return failCurrentRep(
      session: updatedSession,
      profile: profile,
      currentHand: currentHand,
    );
  }

  /// Complete a rep for a specific hand (left or right only mode)
  TrainingSessionEntity _completeRepForHand(
    TrainingSessionEntity session,
    EnduranceProfileEntity profile,
    HandSelection hand,
  ) {
    if (hand == HandSelection.left) {
      final newLeftRep = session.leftCurrentRep + 1;
      
      // Check if this completes the current set
      if (newLeftRep > session.leftTotalRepsInCurrentSet) {
        // Move to next set
        final newLeftSet = session.leftCurrentSet + 1;
        
        // Check if we have more sets
        if (newLeftSet <= session.leftTotalSets) {
          // Get reps for the new set
          final newSetReps = newLeftSet <= profile.setsConfig.length 
              ? profile.setsConfig[newLeftSet - 1].reps 
              : profile.setsConfig.last.reps;
          
          return session.copyWith(
            leftCurrentSet: newLeftSet,
            leftCurrentRep: 1, // Reset to 0 when starting new set
            leftTotalRepsInCurrentSet: newSetReps,
          );
        } else {
          // Training completed - increment set to indicate completion
          return session.copyWith(
            leftCurrentSet: newLeftSet, // This will be totalSets + 1
            leftCurrentRep: 1, // Reset to 0 when training completed
          );
        }
      } else {
        // Just increment the rep
        return session.copyWith(leftCurrentRep: newLeftRep);
      }
    } else if (hand == HandSelection.right) {
      final newRightRep = session.rightCurrentRep + 1;
      
      // Check if this completes the current set
      if (newRightRep > session.rightTotalRepsInCurrentSet) {
        // Move to next set
        final newRightSet = session.rightCurrentSet + 1;
        
        // Check if we have more sets
        if (newRightSet <= session.rightTotalSets) {
          // Get reps for the new set
          final newSetReps = newRightSet <= profile.setsConfig.length 
              ? profile.setsConfig[newRightSet - 1].reps 
              : profile.setsConfig.last.reps;
          
          return session.copyWith(
            rightCurrentSet: newRightSet,
            rightCurrentRep: 1, // Reset to 0 when starting new set
            rightTotalRepsInCurrentSet: newSetReps,
          );
        } else {
          // Training completed - increment set to indicate completion
          return session.copyWith(
            rightCurrentSet: newRightSet, // This will be totalSets + 1
            rightCurrentRep: 1, // Reset to 0 when training completed
          );
        }
      } else {
        // Just increment the rep
        return session.copyWith(rightCurrentRep: newRightRep);
      }
    }
    
    return session;
  }

  /// Complete a rep for both hands mode and determine hand switching
  EnduranceRepResult _completeRepForBothHands(
    TrainingSessionEntity session,
    EnduranceProfileEntity profile,
    HandSelection currentHand,
  ) {
    if (currentHand == HandSelection.right) {
      final newRightRep = session.rightCurrentRep + 1;
      
      // Check if this completes the current rep within the set
      if (newRightRep <= session.rightTotalRepsInCurrentSet) {
        // Just increment the right hand rep, stay on right hand
        return EnduranceRepResult(
          session: session.copyWith(rightCurrentRep: newRightRep),
          newHand: currentHand,
        );
      } else {
        // Completed all reps in this set for right hand
        final newRightSet = session.rightCurrentSet + 1;
        
        // Always switch to left hand after completing a set (even if it's the last set)
        // The left hand will determine if training continues or not
        if (newRightSet <= session.rightTotalSets) {
          // More sets to do, update to next set
          final newSetReps = newRightSet <= profile.setsConfig.length 
              ? profile.setsConfig[newRightSet - 1].reps 
              : profile.setsConfig.last.reps;
          
          return EnduranceRepResult(
            session: session.copyWith(
              rightCurrentSet: newRightSet,
              rightCurrentRep: 1, // Reset to 0 when starting new set
              rightTotalRepsInCurrentSet: newSetReps,
            ),
            newHand: HandSelection.left, // Switch to left
          );
        } else {
          // Right hand completed all sets - increment set counter and switch to left
          return EnduranceRepResult(
            session: session.copyWith(
              rightCurrentSet: newRightSet, // This will be totalSets + 1
              rightCurrentRep: 1, // Reset to 0 when training completed
            ),
            newHand: HandSelection.left, // Switch to left even after last set
          );
        }
      }
    } else if (currentHand == HandSelection.left) {
      final newLeftRep = session.leftCurrentRep + 1;
      
      // Check if this completes the current rep within the set
      if (newLeftRep <= session.leftTotalRepsInCurrentSet) {
        // Just increment the left hand rep, stay on left hand
        return EnduranceRepResult(
          session: session.copyWith(leftCurrentRep: newLeftRep),
          newHand: currentHand,
        );
      } else {
        // Completed all reps in this set for left hand
        final newLeftSet = session.leftCurrentSet + 1;
        
        // Always switch to right hand after completing a set (even if it's the last set)
        // The right hand will determine if training continues or not
        if (newLeftSet <= session.leftTotalSets) {
          // More sets to do, update to next set
          final newSetReps = newLeftSet <= profile.setsConfig.length 
              ? profile.setsConfig[newLeftSet - 1].reps 
              : profile.setsConfig.last.reps;
          
          return EnduranceRepResult(
            session: session.copyWith(
              leftCurrentSet: newLeftSet,
              leftCurrentRep: 1, // Reset to 0 when starting new set
              leftTotalRepsInCurrentSet: newSetReps,
            ),
            newHand: HandSelection.right, // Switch to right
          );
        } else {
          // Left hand completed all sets - increment set counter and switch to right
          return EnduranceRepResult(
            session: session.copyWith(
              leftCurrentSet: newLeftSet, // This will be totalSets + 1
              leftCurrentRep: 1, // Reset to 0 when training completed
            ),
            newHand: HandSelection.right, // Switch to right even after last set
          );
        }
      }
    }
    
    return EnduranceRepResult(session: session, newHand: currentHand);
  }

  /// Check if endurance training is completed for the given profile and session
  bool isEnduranceTrainingCompleted({
    required TrainingSessionEntity session,
    required EnduranceProfileEntity profile,
  }) {
    debugPrint('🔍 [EnduranceService] Checking completion:');
    debugPrint('  - Target hands: ${profile.targetHands}');
    debugPrint('  - Left: set ${session.leftCurrentSet}/${session.leftTotalSets}, rep ${session.leftCurrentRep}/${session.leftTotalRepsInCurrentSet}');
    debugPrint('  - Right: set ${session.rightCurrentSet}/${session.rightTotalSets}, rep ${session.rightCurrentRep}/${session.rightTotalRepsInCurrentSet}');
    
    bool isCompleted = false;
    
    switch (profile.targetHands) {
      case TargetHands.left:
        // Left hand only: completed when left hand exceeds total sets
        isCompleted = session.leftCurrentSet > session.leftTotalSets;
        debugPrint('  - Left only mode: ${session.leftCurrentSet} > ${session.leftTotalSets} = $isCompleted');
        break;
      case TargetHands.right:
        // Right hand only: completed when right hand exceeds total sets
        isCompleted = session.rightCurrentSet > session.rightTotalSets;
        debugPrint('  - Right only mode: ${session.rightCurrentSet} > ${session.rightTotalSets} = $isCompleted');
        break;
      case TargetHands.both:
        // Both hands: completed when both hands have exceeded their total sets
        final leftDone = session.leftCurrentSet > session.leftTotalSets;
        final rightDone = session.rightCurrentSet > session.rightTotalSets;
        isCompleted = leftDone && rightDone;
        debugPrint('  - Both hands mode: left done=$leftDone, right done=$rightDone, overall=$isCompleted');
        break;
    }
    
    debugPrint('  - Final result: $isCompleted');
    return isCompleted;
  }

  // === DATA COLLECTION METHODS ===

  /// Start timing for current rep
  TrainingSessionEntity startRepTiming(TrainingSessionEntity session) {
    return session.copyWith(currentRepStartTime: DateTime.now());
  }

  /// Complete rep with timing and force data collection
  TrainingSessionEntity completeRepWithData({
    required TrainingSessionEntity session,
    required HandSelection hand,
    required int setNumber,
    required int repNumber,
    required bool isCompleted, // true = completed, false = failed
    required double targetForceKg,
    required int targetPowerPercentage,
    required double tolerancePercentage,
  }) {
    final repEndTime = DateTime.now();
    final repStartTime = session.currentRepStartTime;
    
    if (repStartTime == null) {
      debugPrint('⚠️ [EnduranceSessionService] Rep completed without start time');
      return session;
    }

    // Calculate rep duration
    final repDurationSeconds = repEndTime.difference(repStartTime).inMilliseconds / 1000.0;
    
    // Calculate force metrics from raw data points
    final forceMetrics = calculateRepForceMetrics(
      session: session,
      repStartTime: repStartTime,
      repEndTime: repEndTime,
      targetForceKg: targetForceKg,
      tolerancePercentage: tolerancePercentage,
    );
    
    // Build rep data
    final repData = {
      'status': isCompleted ? 'completed' : 'failed',
      'time_seconds': double.parse(repDurationSeconds.toStringAsFixed(1)),
      'target_force_kg': double.parse(targetForceKg.toStringAsFixed(1)),
      'average_force_kg': forceMetrics.averageForceKg,
      'peak_force_kg': forceMetrics.peakForceKg,
      'time_in_target_zone_seconds': forceMetrics.timeInTargetZoneSeconds,
      'zone_exits_count': forceMetrics.zoneExitsCount,
      'target_power_percentage': targetPowerPercentage,
      'force_std_dev_in_zone': forceMetrics.forceStdDevInZone,
    };

    // Update per-rep data structure
    final updatedPerRepData = Map<String, dynamic>.from(session.perRepData);
    final handKey = hand == HandSelection.left ? 'left_hand' : 'right_hand';
    final setKey = 'set_$setNumber';
    final repKey = 'rep_$repNumber';

    // Ensure nested structure exists
    if (!updatedPerRepData.containsKey(handKey)) {
      updatedPerRepData[handKey] = <String, dynamic>{};
    }
    final handData = updatedPerRepData[handKey] as Map<String, dynamic>;
    
    if (!handData.containsKey(setKey)) {
      handData[setKey] = <String, dynamic>{};
    }
    final setData = handData[setKey] as Map<String, dynamic>;
    
    setData[repKey] = repData;

    // Add to total work time (only if rep was attempted)
    final newTotalWorkTime = session.totalWorkTimeSeconds + repDurationSeconds.round();

    debugPrint('📊 [EnduranceSessionService] Rep data collected: $handKey $setKey $repKey');
    debugPrint('  - Status: ${repData['status']}');
    debugPrint('  - Duration: ${repDurationSeconds.toStringAsFixed(1)}s');
    debugPrint('  - Total work time: ${newTotalWorkTime}s');

    return session.copyWith(
      perRepData: updatedPerRepData,
      totalWorkTimeSeconds: newTotalWorkTime,
      currentRepStartTime: null, // Reset for next rep
    );
  }

  /// Get current rep data for ongoing collection during rep
  Map<String, dynamic> getCurrentRepContext({
    required TrainingSessionEntity session,
    required HandSelection hand,
  }) {
    final setNumber = hand == HandSelection.left ? session.leftCurrentSet : session.rightCurrentSet;
    final repNumber = hand == HandSelection.left ? session.leftCurrentRep : session.rightCurrentRep;
    
    return {
      'hand': hand,
      'set_number': setNumber,
      'rep_number': repNumber,
      'start_time': session.currentRepStartTime,
      'has_start_time': session.currentRepStartTime != null,
    };
  }

  /// Calculate force metrics from raw data points during rep duration
  ForceMetrics calculateRepForceMetrics({
    required TrainingSessionEntity session,
    required DateTime repStartTime,
    required DateTime repEndTime,
    required double targetForceKg,
    required double tolerancePercentage,
  }) {
    // Filter data points to rep duration only
    final repDataPoints = session.dataPoints
        .where((point) => 
            point.timestamp.isAfter(repStartTime) && 
            point.timestamp.isBefore(repEndTime))
        .toList();

    if (repDataPoints.isEmpty) {
      debugPrint('⚠️ [EnduranceSessionService] No data points found for rep duration');
      return ForceMetrics.empty();
    }

    // Calculate basic force statistics
    final forceValues = repDataPoints.map((point) => point.value).toList();
    final averageForce = forceValues.reduce((a, b) => a + b) / forceValues.length;
    final peakForce = forceValues.reduce((a, b) => a > b ? a : b);

    // Calculate target zone boundaries
    final toleranceRange = targetForceKg * (tolerancePercentage / 100.0);
    final lowerBound = targetForceKg - toleranceRange;
    final upperBound = targetForceKg + toleranceRange;

    // Track time in target zone and zone exits
    double timeInTargetZone = 0.0;
    int zoneExitsCount = 0;
    bool wasInZone = false;
    List<double> inZoneValues = [];

    for (int i = 0; i < repDataPoints.length; i++) {
      final point = repDataPoints[i];
      final isInZone = point.value >= lowerBound && point.value <= upperBound;
      
      if (isInZone) {
        inZoneValues.add(point.value);
        // Calculate time increment (assuming ~60Hz data)
        if (i > 0) {
          final timeDelta = point.timestamp.difference(repDataPoints[i - 1].timestamp);
          timeInTargetZone += timeDelta.inMilliseconds / 1000.0;
        }
      }
      
      // Detect zone exits (transition from in-zone to out-of-zone)
      if (wasInZone && !isInZone) {
        zoneExitsCount++;
      }
      
      wasInZone = isInZone;
    }

    // Calculate standard deviation for in-zone values
    double? forceStdDevInZone;
    if (inZoneValues.length > 1) {
      final inZoneAverage = inZoneValues.reduce((a, b) => a + b) / inZoneValues.length;
      final variance = inZoneValues
          .map((value) => math.pow(value - inZoneAverage, 2))
          .reduce((a, b) => a + b) / inZoneValues.length;
      forceStdDevInZone = math.sqrt(variance);
    }

    debugPrint('📊 [ForceMetrics] Calculated for ${forceValues.length} data points:');
    debugPrint('  - Average: ${averageForce.toStringAsFixed(1)}kg');
    debugPrint('  - Peak: ${peakForce.toStringAsFixed(1)}kg');
    debugPrint('  - Target zone time: ${timeInTargetZone.toStringAsFixed(1)}s');
    debugPrint('  - Zone exits: $zoneExitsCount');

    return ForceMetrics(
      averageForceKg: double.parse(averageForce.toStringAsFixed(1)),
      peakForceKg: double.parse(peakForce.toStringAsFixed(1)),
      timeInTargetZoneSeconds: double.parse(timeInTargetZone.toStringAsFixed(1)),
      zoneExitsCount: zoneExitsCount,
      forceStdDevInZone: forceStdDevInZone != null ? double.parse(forceStdDevInZone.toStringAsFixed(1)) : null,
      dataPointsCount: forceValues.length,
    );
  }

  /// Get power percentage for specific set from profile configuration
  int _getPowerPercentageForSet(EnduranceProfileEntity profile, int currentSet) {
    // Ensure set index is valid (1-based to 0-based)
    final setIndex = currentSet - 1;
    if (setIndex < 0 || setIndex >= profile.setsConfig.length) {
      // Fallback to first set configuration if invalid index
      return profile.setsConfig.isNotEmpty ? profile.setsConfig.first.power : 40;
    }
    
    return profile.setsConfig[setIndex].power;
  }
}

/// Result class for endurance rep completion
class EnduranceRepResult {
  final TrainingSessionEntity session;
  final HandSelection newHand;
  final bool isCompleted;

  const EnduranceRepResult({
    required this.session,
    required this.newHand,
    this.isCompleted = false,
  });
}

/// Force metrics calculated from raw data points during rep
class ForceMetrics {
  final double averageForceKg;
  final double peakForceKg;
  final double timeInTargetZoneSeconds;
  final int zoneExitsCount;
  final double? forceStdDevInZone;
  final int dataPointsCount;

  const ForceMetrics({
    required this.averageForceKg,
    required this.peakForceKg,
    required this.timeInTargetZoneSeconds,
    required this.zoneExitsCount,
    required this.forceStdDevInZone,
    required this.dataPointsCount,
  });

  /// Create empty metrics for cases with no data
  factory ForceMetrics.empty() => const ForceMetrics(
    averageForceKg: 0.0,
    peakForceKg: 0.0,
    timeInTargetZoneSeconds: 0.0,
    zoneExitsCount: 0,
    forceStdDevInZone: null,
    dataPointsCount: 0,
  );

  /// Check if metrics contain valid data
  bool get hasData => dataPointsCount > 0;
}

/// Extension to convert HandSelection to TargetHands
extension HandSelectionX on HandSelection {
  TargetHands toTargetHands() {
    switch (this) {
      case HandSelection.left:
        return TargetHands.left;
      case HandSelection.right:
        return TargetHands.right;
      case HandSelection.none:
        return TargetHands.both; // Default fallback
    }
  }
}