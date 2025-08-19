import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/endurance_profile_controller.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../../domain/entities/training_display_state_entity.dart';
import '../../domain/services/endurance_target_calculation_service.dart';
import '../providers/max_pull_data_provider.dart';
import '../providers/success_gradient_provider.dart';
import '../services/endurance_animation_service.dart';
import 'training_display_widget.dart';
import 'endurance_state_widgets.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../device/domain/entities/training_session_entity.dart';

class EnduranceTrainingDisplayWidget extends ConsumerStatefulWidget {
  final double? currentValue;
  final double? maxValue;
  final int? timeRemaining;
  final bool hasReachedThreshold;

  const EnduranceTrainingDisplayWidget({
    super.key,
    this.currentValue,
    this.maxValue,
    this.timeRemaining,
    this.hasReachedThreshold = false,
  });

  @override
  ConsumerState<EnduranceTrainingDisplayWidget> createState() => 
      _EnduranceTrainingDisplayWidgetState();
}

class _EnduranceTrainingDisplayWidgetState 
    extends ConsumerState<EnduranceTrainingDisplayWidget> 
    with TickerProviderStateMixin {
  int _remainingHoldTime = 0;
  int _remainingRestTime = 0;
  bool _isInHoldPhase = false;
  bool _isShowingDown = false;
  bool _isInRestPhase = false;
  bool _shouldShowInitialPull = false;
  final _animationService = EnduranceAnimationService();
  final _targetCalculationService = EnduranceTargetCalculationService();
  
  @override
  void initState() {
    super.initState();
    // Don't start timer in initState, wait for user to enter target zone
  }
  
  @override
  void didUpdateWidget(EnduranceTrainingDisplayWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    final isInTargetZone = _isCurrentValueInTargetZone();
    final currentValue = widget.currentValue ?? 0.0;
    
    // Handle "DOWN" state cleanup - when user releases below 1kg
    if (_isShowingDown && currentValue < 1.0) {
      _completeHoldSequence();
      return;
    }
    
    // Handle entering target zone during PULL state - reset flag and start hold timer
    if (widget.hasReachedThreshold && isInTargetZone && _shouldShowInitialPull) {
      setState(() {
        _shouldShowInitialPull = false;
      });
      _checkAndStartHoldTimer();
    }
    // Start hold timer when entering target zone (normal case)
    else if (widget.hasReachedThreshold && isInTargetZone && !_isInHoldPhase && !_isShowingDown && !_isInRestPhase) {
      _checkAndStartHoldTimer();
    } 
    // Handle zone changes when already in hold phase
    else if (_isInHoldPhase && !_isShowingDown) {
      if (isInTargetZone && (_animationService.isAnimationPaused || _animationService.isInGracePeriod)) {
        // Resume animation when back in zone
        _animationService.resumeAnimation();
        _animationService.cancelGracePeriod();
      } else if (!isInTargetZone && !_animationService.isAnimationPaused && !_animationService.isInGracePeriod) {
        // Start grace period when out of zone
        _startGracePeriod();
      }
    }
  }
  
  @override
  void dispose() {
    _animationService.dispose();
    super.dispose();
  }
  
  void _checkAndStartHoldTimer() {
    final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    
    // Only start timer if we're actually in the target zone
    if (widget.hasReachedThreshold && 
        selectedProfile != null && 
        !_isInHoldPhase &&
        _isCurrentValueInTargetZone()) {
      _startHoldTimer(selectedProfile.workDurationSeconds);
    }
  }
  
  void _startHoldTimer(int duration) {
    setState(() {
      _isInHoldPhase = true;
      _remainingHoldTime = duration;
      _shouldShowInitialPull = false;
    });
    
    _animationService.startHoldTimer(
      duration: duration,
      vsync: this,
      onTimerComplete: _showDownState,
      onTimerTick: (tick) {
        if (mounted) {
          setState(() {
            _remainingHoldTime--;
          });
          
          if (_remainingHoldTime <= 0) {
            _showDownState();
          }
        }
      },
      isInTargetZone: _isCurrentValueInTargetZone,
    );
  }
  
  void _showDownState() {
    setState(() {
      _isShowingDown = true;
      _isInHoldPhase = false;
      _remainingHoldTime = 0;
    });
    
    // Show success gradient background
    Future(() {
      if (mounted) {
        ref.read(successGradientNotifierProvider.notifier).showSuccessGradient();
      }
    });
  }

  void _completeHoldSequence() {
    setState(() {
      _isShowingDown = false;
      _isInHoldPhase = false;
      _remainingHoldTime = 0;
    });
    
    // Hide success gradient background and complete rep after widget tree is done building
    Future(() {
      if (mounted) {
        ref.read(successGradientNotifierProvider.notifier).hideSuccessGradient();
        // Complete the rep and update counters
        ref.read(trainingModeControllerProvider.notifier).completeEnduranceRep();
      }
    });
    
    // Check if we should show rest timer or skip it
    if (_shouldShowRestTimer()) {
      _startRestTimer();
    } else {
      // Skip rest timer and go directly to next pull state
      setState(() {
        _shouldShowInitialPull = true;
      });
    }
  }

  bool _shouldShowRestTimer() {
    final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    final trainingState = ref.read(trainingModeControllerProvider);
    final currentSession = trainingState.currentSession;
    
    if (selectedProfile == null || currentSession == null) return true;
    
    // For "both hands" mode, check if this is the last rep of a set
    if (selectedProfile.targetHands == TargetHands.both) {
      final selectedHand = trainingState.selectedHand;
      
      if (selectedHand == HandSelection.right) {
        // Check if this is the last rep of the current set for right hand
        return currentSession.rightCurrentRep < currentSession.rightTotalRepsInCurrentSet;
      } else if (selectedHand == HandSelection.left) {
        // Check if this is the last rep of the current set for left hand
        return currentSession.leftCurrentRep < currentSession.leftTotalRepsInCurrentSet;
      }
    }
    
    // For single hand modes, always show rest timer between reps
    return true;
  }

  void _startRestTimer() {
    final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    
    if (selectedProfile == null) return;
    
    setState(() {
      _isInRestPhase = true;
      _remainingRestTime = selectedProfile.restDurationSeconds;
    });
    
    _animationService.startRestTimer(
      duration: selectedProfile.restDurationSeconds,
      vsync: this,
      onTimerComplete: _stopRestTimer,
      onTimerTick: (tick) {
        if (mounted) {
          setState(() {
            _remainingRestTime--;
          });
        }
      },
    );
  }

  void _stopRestTimer() {
    setState(() {
      _isInRestPhase = false;
      _remainingRestTime = 0;
      _shouldShowInitialPull = true;
    });
  }


  void _startGracePeriod() {
    _animationService.startGracePeriod(
      () {
        if (mounted) {
          setState(() {
            _isInHoldPhase = false;
          });
        }
      },
      this,
    );
  }


  bool _isCurrentValueInTargetZone() {
    final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    final currentValue = widget.currentValue ?? 0.0;
    
    if (selectedProfile == null || currentValue < 0.5) {
      return false;
    }

    // Get current training session to determine which set we're on
    final trainingState = ref.read(trainingModeControllerProvider);
    final currentSession = trainingState.currentSession;
    
    if (currentSession == null) {
      return false;
    }

    // Determine current set based on target hands configuration
    int currentSet;
    switch (selectedProfile.targetHands) {
      case TargetHands.left:
        currentSet = currentSession.leftCurrentSet;
        break;
      case TargetHands.right:
        currentSet = currentSession.rightCurrentSet;
        break;
      case TargetHands.both:
        // For both hands mode, use the currently selected hand's set
        final selectedHand = trainingState.selectedHand;
        currentSet = selectedHand == HandSelection.left 
            ? currentSession.leftCurrentSet 
            : currentSession.rightCurrentSet;
        break;
    }

    // Get max pull statistics from provider - handle async loading
    final maxPullStatsAsync = ref.read(maxPullStatisticsProvider());
    
    return maxPullStatsAsync.when(
      data: (maxPullStats) {
        // Calculate target zone for the actual current set
        final targetZone = _targetCalculationService.calculateTargetZone(
          profile: selectedProfile,
          currentSet: currentSet,
          maxPullStats: maxPullStats,
        );
        
        if (targetZone == null) {
          return false;
        }
        
        // Check if current value is within target zone bounds
        return currentValue >= targetZone.lowerBound && currentValue <= targetZone.upperBound;
      },
      loading: () => false, // Not in zone while loading
      error: (_, __) => false, // Not in zone on error
    );
  }

  String _getPullMessage(TargetHands targetHands) {
    switch (targetHands) {
      case TargetHands.left:
        return 'PULL LH';
      case TargetHands.right:
        return 'PULL RH';
      case TargetHands.both:
        // For both hands mode, show message based on currently selected hand
        final trainingState = ref.read(trainingModeControllerProvider);
        final selectedHand = trainingState.selectedHand;
        return selectedHand == HandSelection.left ? 'PULL LH' : 'PULL RH';
    }
  }






  @override
  Widget build(BuildContext context) {
    final enduranceProfileState = ref.watch(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    
    if (selectedProfile == null) {
      return const SizedBox.shrink();
    }
    
    if (!widget.hasReachedThreshold || _shouldShowInitialPull) {
      // Show custom pull message for endurance with hand specification
      return EndurancePullStateWidget(
        pullMessage: _getPullMessage(selectedProfile.targetHands),
      );
    } else if (_isShowingDown) {
      // Show "DOWN" message after successful hold completion
      return const EnduranceDownStateWidget();
    } else if (_isInRestPhase) {
      // Show rest timer with next hand indication
      final trainingState = ref.read(trainingModeControllerProvider);
      return EnduranceRestStateWidget(
        remainingRestTime: _remainingRestTime,
        targetHands: selectedProfile.targetHands,
        currentHand: trainingState.selectedHand, // Pass current hand for both mode
        depletionAnimation: _animationService.depletionAnimation,
      );
    } else if ((_isInHoldPhase || _animationService.isInGracePeriod) && _remainingHoldTime > 0) {
      // Show hold countdown during hold phase or grace period
      return EnduranceHoldStateWidget(
        remainingHoldTime: _remainingHoldTime,
        isAnimationPaused: _animationService.isAnimationPaused,
        isInGracePeriod: _animationService.isInGracePeriod,
        depletionAnimation: _animationService.depletionAnimation,
        pulseAnimation: _animationService.pulseAnimation,
      );
    } else {
      // Show force reading when not in hold phase or after grace period expires
      return TrainingDisplayWidget(
        trainingMode: 'endurance',
        currentValue: widget.currentValue,
        maxValue: widget.maxValue,
        hasReachedThreshold: widget.hasReachedThreshold,
        forceState: TrainingDisplayState.activeReading,
      );
    }
  }
}