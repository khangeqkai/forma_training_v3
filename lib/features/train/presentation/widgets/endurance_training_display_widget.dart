import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/endurance_profile_controller.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../../domain/entities/training_display_state_entity.dart';
import '../../domain/services/endurance_target_calculation_service.dart';
import '../providers/max_pull_data_provider.dart';
import '../providers/success_gradient_provider.dart';
import '../providers/rest_gradient_provider.dart';
import '../services/endurance_animation_service.dart';
import 'training_display_widget.dart';
import 'endurance_state_widgets.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../device/domain/entities/training_session_entity.dart';

enum RestType {
  none,
  betweenReps,
  betweenSets,
}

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
  RestType _currentRestType = RestType.none;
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
    
    // Check if skip was triggered from external source (skip button)
    final trainingState = ref.read(trainingModeControllerProvider);
    if (trainingState.skipRepTriggered) {
      debugPrint('🔄 [EnduranceDisplay] External skip triggered, cancelling all timers and resetting state');
      _handleExternalSkip();
      return;
    }
    
    // CRITICAL: During rest phases, ignore ALL user input - rest timer must complete uninterrupted
    if (_isInRestPhase) {
      return;
    }
    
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
    
    // Only start timer if we're actually in the target zone AND not in rest phase
    if (widget.hasReachedThreshold && 
        selectedProfile != null && 
        !_isInHoldPhase &&
        !_isInRestPhase &&  // CRITICAL: Don't start hold timer during rest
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
    // CRITICAL: Don't show DOWN state during rest phase
    if (_isInRestPhase) {
      return;
    }
    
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

  /// Handle external skip trigger based on current state
  void _handleExternalSkip() {
    debugPrint('🔄 [EnduranceDisplay] Handling external skip...');
    debugPrint('  - In rest phase: $_isInRestPhase');
    debugPrint('  - Rest type: $_currentRestType');
    debugPrint('  - In hold phase: $_isInHoldPhase');
    debugPrint('  - Showing down: $_isShowingDown');
    
    // Cancel all timers without disposing controllers (allows reuse)
    _animationService.cancelAllTimers();
    
    // Reset the skip flags immediately after processing
    Future.microtask(() {
      if (mounted) {
        ref.read(trainingModeControllerProvider.notifier).resetSkipFlags();
      }
    });
    
    if (_isInRestPhase) {
      // Handle skip during rest periods
      if (_currentRestType == RestType.betweenSets) {
        // Skip only the rest between sets - proceed to next set
        debugPrint('🔄 [EnduranceDisplay] Skipping rest between sets');
        _skipRestBetweenSets();
      } else if (_currentRestType == RestType.betweenReps) {
        // Skip the entire rep during rest between reps
        debugPrint('🔄 [EnduranceDisplay] Skipping entire rep during rest between reps');
        _skipEntireRep();
      }
    } else {
      // Handle skip during active training (hold, down, pull)
      debugPrint('🔄 [EnduranceDisplay] Skipping current rep during active training');
      _skipCurrentRep();
    }
  }

  /// Skip only the rest period between sets
  void _skipRestBetweenSets() {
    setState(() {
      _isInRestPhase = false;
      _remainingRestTime = 0;
      _currentRestType = RestType.none;
      _shouldShowInitialPull = true; // Ready for next set
    });
    
    Future(() {
      if (mounted) {
        ref.read(restGradientNotifierProvider.notifier).hideRestGradient();
        // No rep progression needed - just end the rest
      }
    });
  }

  /// Skip entire rep during rest between reps
  void _skipEntireRep() {
    setState(() {
      _isInRestPhase = false;
      _remainingRestTime = 0;
      _currentRestType = RestType.none;
    });
    
    Future(() {
      if (mounted) {
        ref.read(successGradientNotifierProvider.notifier).hideSuccessGradient();
        
        // Fail and progress the rep atomically
        ref.read(trainingModeControllerProvider.notifier).skipEnduranceRepAtomic();
        
        // Check what comes next after skipping the rep
        final restType = _determineRestType();
        if (restType == RestType.betweenSets) {
          _startRestBetweenSets();
        } else if (restType == RestType.betweenReps) {
          _startRestBetweenReps();
        } else {
          setState(() {
            _shouldShowInitialPull = true;
          });
        }
      }
    });
  }

  /// Skip current rep during active training
  void _skipCurrentRep() {
    // Reset current active state
    setState(() {
      _isInHoldPhase = false;
      _isShowingDown = false;
      _remainingHoldTime = 0;
    });
    
    Future(() {
      if (mounted) {
        ref.read(successGradientNotifierProvider.notifier).hideSuccessGradient();
        
        // Fail and progress the rep atomically
        ref.read(trainingModeControllerProvider.notifier).skipEnduranceRepAtomic();
        
        // Determine what comes next
        final restType = _determineRestType();
        if (restType == RestType.betweenSets) {
          _startRestBetweenSets();
        } else if (restType == RestType.betweenReps) {
          _startRestBetweenReps();
        } else {
          setState(() {
            _shouldShowInitialPull = true;
          });
        }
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
        
        // Determine what type of rest to show AFTER rep completion
        final restType = _determineRestType();
        if (restType == RestType.betweenSets) {
          _startRestBetweenSets();
        } else if (restType == RestType.betweenReps) {
          _startRestBetweenReps();
        } else {
          // No rest needed (training complete or immediate next pull)
          setState(() {
            _shouldShowInitialPull = true;
          });
        }
      }
    });
  }

  RestType _determineRestType() {
    final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    final trainingState = ref.read(trainingModeControllerProvider);
    final currentSession = trainingState.currentSession;
    
    if (selectedProfile == null || currentSession == null) return RestType.none;
    
    // For both hands mode, check if both hands are at the same set and at rep 1
    // This indicates both just completed the previous set
    if (selectedProfile.targetHands == TargetHands.both) {
      final bothOnSameSet = currentSession.leftCurrentSet == currentSession.rightCurrentSet;
      final bothAtRep1 = currentSession.leftCurrentRep == 1 && currentSession.rightCurrentRep == 1;
      
      if (bothOnSameSet && bothAtRep1) {
        // Check if this is the final set (both hands completed all sets)
        if (currentSession.leftCurrentSet > currentSession.leftTotalSets) {
          // Training complete
          return RestType.none;
        } else if (currentSession.leftCurrentSet == 1) {
          // First rep of first set for both hands - no rest, go straight to PULL
          return RestType.none;
        } else {
          // Both hands just completed the same set - show rest between sets
          return RestType.betweenSets;
        }
      }
    }
    
    // Handle single hand modes
    if (selectedProfile.targetHands == TargetHands.left) {
      // Check if training is complete
      if (currentSession.leftCurrentSet > currentSession.leftTotalSets) {
        return RestType.none;
      }
      // Check if just completed a set (at rep 1 of a new set)
      if (currentSession.leftCurrentRep == 1 && currentSession.leftCurrentSet > 1) {
        return RestType.betweenSets;
      }
      // Check if first rep of first set - no rest needed for failed first rep
      if (currentSession.leftCurrentRep == 1 && currentSession.leftCurrentSet == 1) {
        return RestType.none;
      }
    } else if (selectedProfile.targetHands == TargetHands.right) {
      // Check if training is complete
      if (currentSession.rightCurrentSet > currentSession.rightTotalSets) {
        return RestType.none;
      }
      // Check if just completed a set (at rep 1 of a new set)  
      if (currentSession.rightCurrentRep == 1 && currentSession.rightCurrentSet > 1) {
        return RestType.betweenSets;
      }
      // Check if first rep of first set - no rest needed for failed first rep
      if (currentSession.rightCurrentRep == 1 && currentSession.rightCurrentSet == 1) {
        return RestType.none;
      }
    }
    
    // Default to rest between reps
    return RestType.betweenReps;
  }


  void _startRestBetweenReps() {
    final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    
    if (selectedProfile == null) return;
    
    // Skip rest phase if duration is 0
    if (selectedProfile.restDurationSeconds == 0) {
      setState(() {
        _shouldShowInitialPull = true;
      });
      return;
    }
    
    setState(() {
      // CRITICAL: Reset ALL hold-related state before starting rest
      _isInHoldPhase = false;
      _isShowingDown = false;
      _remainingHoldTime = 0;
      // Start rest state
      _isInRestPhase = true;
      _currentRestType = RestType.betweenReps;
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

  void _startRestBetweenSets() {
    final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    
    if (selectedProfile == null) return;
    
    // Skip rest phase if duration is 0
    if (selectedProfile.restBetweenSetsSeconds == 0) {
      setState(() {
        _shouldShowInitialPull = true;
      });
      return;
    }
    
    setState(() {
      // CRITICAL: Reset ALL hold-related state before starting rest
      _isInHoldPhase = false;
      _isShowingDown = false;
      _remainingHoldTime = 0;
      // Start rest state
      _isInRestPhase = true;
      _currentRestType = RestType.betweenSets;
      _remainingRestTime = selectedProfile.restBetweenSetsSeconds;
    });
    
    // Show rest gradient background
    Future(() {
      if (mounted) {
        ref.read(restGradientNotifierProvider.notifier).showRestGradient();
      }
    });
    
    _animationService.startRestTimer(
      duration: selectedProfile.restBetweenSetsSeconds,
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
      // CRITICAL: Completely reset ALL state when rest ends
      _isInRestPhase = false;
      _remainingRestTime = 0;
      _currentRestType = RestType.none;
      _isInHoldPhase = false;
      _isShowingDown = false;
      _remainingHoldTime = 0;
      _shouldShowInitialPull = true;
    });
    
    // Hide rest gradient background
    Future(() {
      if (mounted) {
        ref.read(restGradientNotifierProvider.notifier).hideRestGradient();
        
        // SMART: If user is already in target zone when rest ends, start hold timer immediately
        if (widget.hasReachedThreshold && _isCurrentValueInTargetZone()) {
          _checkAndStartHoldTimer();
        }
      }
    });
  }


  void _startGracePeriod() {
    final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    
    if (selectedProfile == null) return;
    
    _animationService.startGracePeriod(
      () {
        if (mounted) {
          // Grace period expired - this is a failed rep
          _handleFailedRep();
        }
      },
      this,
      gracePeriodSeconds: selectedProfile.outOfZoneGracePeriodSeconds,
    );
  }
  
  void _handleFailedRep() {
    final currentValue = widget.currentValue ?? 0.0;
    
    // Mark rep as failed (increment failed counter)
    ref.read(trainingModeControllerProvider.notifier).failEnduranceRep();
    
    // Check if user has already released
    if (currentValue < 1.0) {
      // User has released - skip the failed rep and move to next
      setState(() {
        _isInHoldPhase = false;
        _remainingHoldTime = 0;
      });
      
      // Skip to next rep by calling completeEnduranceRep
      ref.read(trainingModeControllerProvider.notifier).completeEnduranceRep();
      
      // Determine what type of rest to show after skipping the rep
      final restType = _determineRestType();
      if (restType == RestType.betweenSets) {
        _startRestBetweenSets();
      } else if (restType == RestType.betweenReps) {
        _startRestBetweenReps();
      } else {
        setState(() {
          _shouldShowInitialPull = true;
        });
      }
    } else {
      // User is still pulling - show DOWN status
      setState(() {
        _isInHoldPhase = false;
        _isShowingDown = true;
        _remainingHoldTime = 0;
      });
      
      // Show failure gradient background
      Future(() {
        if (mounted) {
          ref.read(successGradientNotifierProvider.notifier).showSuccessGradient();
        }
      });
    }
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

    // Get max pull statistics from provider - use device-specific stats if preferred device is set
    final maxPullStatsAsync = selectedProfile.preferredDeviceId != null
        ? ref.read(maxPullStatisticsByDeviceProvider(selectedProfile.preferredDeviceId!))
        : ref.read(maxPullStatisticsProvider());
    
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
        final trainingState = ref.watch(trainingModeControllerProvider);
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
    
    // CRITICAL: Rest phase has HIGHEST priority - overrides everything else
    if (_isInRestPhase) {
      // Show rest timer with next hand indication
      final trainingState = ref.watch(trainingModeControllerProvider);
      return EnduranceRestStateWidget(
        remainingRestTime: _remainingRestTime,
        targetHands: selectedProfile.targetHands,
        currentHand: trainingState.selectedHand, // Pass current hand for both mode
        depletionAnimation: _animationService.depletionAnimation,
        isRestBetweenSets: _currentRestType == RestType.betweenSets,
      );
    } else if (!widget.hasReachedThreshold || _shouldShowInitialPull) {
      // Show custom pull message for endurance with hand specification
      return EndurancePullStateWidget(
        pullMessage: _getPullMessage(selectedProfile.targetHands),
      );
    } else if (_isShowingDown) {
      // Show "DOWN" message - always green as it's an action instruction
      return const EnduranceDownStateWidget();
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