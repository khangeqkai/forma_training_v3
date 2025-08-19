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
        // Only left hand is active
        leftCurrentSet = 1;
        leftCurrentRep = 1;
        leftTotalSets = profile.sets;
        leftTotalRepsInCurrentSet = firstSetReps;
        // Right hand inactive
        rightCurrentSet = 0;
        rightCurrentRep = 0;
        rightTotalSets = 0;
        rightTotalRepsInCurrentSet = 0;
        break;
      case TargetHands.right:
        // Only right hand is active
        rightCurrentSet = 1;
        rightCurrentRep = 1;
        rightTotalSets = profile.sets;
        rightTotalRepsInCurrentSet = firstSetReps;
        // Left hand inactive
        leftCurrentSet = 0;
        leftCurrentRep = 0;
        leftTotalSets = 0;
        leftTotalRepsInCurrentSet = 0;
        break;
      case TargetHands.both:
        // Both hands are active with same progress
        leftCurrentSet = 1;
        leftCurrentRep = 1;
        leftTotalSets = profile.sets;
        leftTotalRepsInCurrentSet = firstSetReps;
        rightCurrentSet = 1;
        rightCurrentRep = 1;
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
    switch (profile.targetHands) {
      case TargetHands.left:
        final updatedSession = _completeRepForHand(session, profile, HandSelection.left);
        return EnduranceRepResult(session: updatedSession, newHand: currentHand);
      case TargetHands.right:
        final updatedSession = _completeRepForHand(session, profile, HandSelection.right);
        return EnduranceRepResult(session: updatedSession, newHand: currentHand);
      case TargetHands.both:
        return _completeRepForBothHands(session, profile, currentHand);
    }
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
            leftCurrentRep: 1,
            leftTotalRepsInCurrentSet: newSetReps,
          );
        } else {
          // Training completed - keep current state
          return session;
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
            rightCurrentRep: 1,
            rightTotalRepsInCurrentSet: newSetReps,
          );
        } else {
          // Training completed - keep current state
          return session;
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
              rightCurrentRep: 1,
              rightTotalRepsInCurrentSet: newSetReps,
            ),
            newHand: HandSelection.left, // Switch to left
          );
        } else {
          // Right hand completed all sets, but still switch to left
          // Left hand might still have sets to complete
          return EnduranceRepResult(
            session: session,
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
              leftCurrentRep: 1,
              leftTotalRepsInCurrentSet: newSetReps,
            ),
            newHand: HandSelection.right, // Switch to right
          );
        } else {
          // Left hand completed all sets, but still switch to right
          // Right hand might still have sets to complete
          return EnduranceRepResult(
            session: session,
            newHand: HandSelection.right, // Switch to right even after last set
          );
        }
      }
    }
    
    return EnduranceRepResult(session: session, newHand: currentHand);
  }
}

/// Result class for endurance rep completion
class EnduranceRepResult {
  final TrainingSessionEntity session;
  final HandSelection newHand;

  const EnduranceRepResult({
    required this.session,
    required this.newHand,
  });
}