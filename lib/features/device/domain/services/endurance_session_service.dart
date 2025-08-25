import 'package:flutter/foundation.dart';
import '../entities/training_session_entity.dart';
import '../../../train/domain/entities/endurance_profile_entity.dart';

/// Service for managing endurance training session logic
class EnduranceSessionService {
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