import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/endurance_profile_controller.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../../domain/entities/training_display_state_entity.dart';
import '../../domain/services/endurance_target_calculation_service.dart';
import '../providers/success_gradient_provider.dart';
import '../providers/rest_gradient_provider.dart';
import '../providers/endurance_session_providers.dart';
import '../services/endurance_animation_service.dart';
import '../utils/endurance_display_utils.dart';
import 'training_display_widget.dart';
import 'endurance_state_widgets.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';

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
  bool _isPostRestDown = false; // Flag to track if DOWN is due to force after rest
  bool _isFailedDown = false; // Flag to track if DOWN is due to grace period expiration
  RestType _currentRestType = RestType.none;
  final _animationService = EnduranceAnimationService();
  final _targetCalculationService = EnduranceTargetCalculationService();
  final String _instanceId = DateTime.now().millisecondsSinceEpoch.toString();
  
  bool _repStartTriggered = false; // Flag to ensure REP_START only triggers once

  @override
  void initState() {
    super.initState();
    debugPrint('🏠 [EnduranceDisplay-$_instanceId] Widget initState - creating fresh widget instance');
    // Set initial state to show PULL message
    _shouldShowInitialPull = true;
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
    
    // === TEMPORAL DATA: Trigger REP_START when training is ready (not starting) ===
    if (!_repStartTriggered && !trainingState.isStarting && trainingState.isTrainingActive) {
      _repStartTriggered = true;
      final controller = ref.read(trainingModeControllerProvider.notifier);
      controller.updateEndurancePhase('pull');
      controller.addEnduranceRepStartEvent();
      debugPrint('🎯 [EnduranceDisplay] REP_START triggered - training ready');
    }
    
    // CRITICAL: During rest phases, ignore ALL user input - rest timer must complete uninterrupted
    if (_isInRestPhase) {
      return;
    }
    
    final isInTargetZone = _isCurrentValueInTargetZone();
    final currentValue = widget.currentValue ?? 0.0;
    
    
    // Handle "DOWN" state cleanup - when user releases below 5kg
    if (_isShowingDown && currentValue < 5.0) {
      debugPrint('🎯 [EnduranceDisplay] DOWN cleanup triggered! _isPostRestDown=$_isPostRestDown, _isFailedDown=$_isFailedDown');
      if (_isPostRestDown) {
        // This is a post-rest DOWN - just transition to PULL without completing rep
        _transitionToNextPull();
      } else if (_isFailedDown) {
        // This is a failed rep - user released after grace period expiration
        // === TEMPORAL DATA: Rep failed event (user released below 5kg after failure) ===
        ref.read(trainingModeControllerProvider.notifier).addEnduranceRepFailedEvent();
        
        setState(() {
          _isShowingDown = false;
          _isFailedDown = false;
          _isInHoldPhase = false;
          _remainingHoldTime = 0;
        });
        
        // Skip to next rep by calling completeEnduranceRep
        ref.read(trainingModeControllerProvider.notifier).completeEnduranceRep();
        
        // Determine what type of rest to show after failed rep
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
        // This is a successful hold DOWN - complete the rep
        // === TEMPORAL DATA: Rep success event (IMMEDIATE when user drops below 5kg in DOWN state) ===
        debugPrint('🎯 [EnduranceDisplay] REP_SUCCESS triggered IMMEDIATELY at ${currentValue}kg - DOWN state release');
        ref.read(trainingModeControllerProvider.notifier).addEnduranceRepSuccessEvent();
        
        _completeHoldSequence();
      }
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
    debugPrint('🏠 [EnduranceDisplay-$_instanceId] Widget disposing - cleaning up animation service');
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
      
      debugPrint('🎯 [EnduranceDisplay-$_instanceId] Profile work duration: ${selectedProfile.workDurationSeconds}s, rest duration: ${selectedProfile.restDurationSeconds}s');
      debugPrint('🔍 [EnduranceDisplay-$_instanceId] CALLING _startHoldTimer() with parameter: ${selectedProfile.workDurationSeconds}');
      _startHoldTimer(selectedProfile.workDurationSeconds);
    }
  }
  
  void _startHoldTimer(int duration) {
    final startTime = DateTime.now();
    debugPrint('🔍 [EnduranceDisplay-$_instanceId] _startHoldTimer() RECEIVED parameter: $duration');
    debugPrint('⏱️ [EnduranceDisplay-$_instanceId] _startHoldTimer() starting ${duration}s timer at ${startTime.millisecondsSinceEpoch}');
    
    setState(() {
      _isInHoldPhase = true;
      _remainingHoldTime = duration;
      _shouldShowInitialPull = false;
    });
    
    // === START TIMING TRACKING ===
    ref.read(trainingModeControllerProvider.notifier).startRepTiming();
    
    // === TEMPORAL DATA: Update phase to pull (REP_START already triggered in initState) ===
    final currentSampleCount = ref.read(trainingModeControllerProvider.notifier).hfDataCollectionService.getCurrentSampleCount();
    debugPrint('📈 [EnduranceDisplay-$_instanceId] WORK START: $currentSampleCount samples');
    ref.read(trainingModeControllerProvider.notifier).updateEndurancePhase('pull');
    
    _animationService.startHoldTimer(
      duration: duration,
      vsync: this,
      onTimerComplete: () {
        final callbackFireTime = DateTime.now();
        final timerDuration = callbackFireTime.difference(startTime).inMilliseconds;
        debugPrint('⏱️ [EnduranceDisplay-$_instanceId] Work timer CALLBACK fired after ${timerDuration}ms (expected ${duration * 1000}ms)');
        
        // Add execution timing to track callback delay
        final executionStartTime = DateTime.now();
        final workEndSampleCount = ref.read(trainingModeControllerProvider.notifier).hfDataCollectionService.getCurrentSampleCount();
        debugPrint('📈 [EnduranceDisplay-$_instanceId] WORK END: $workEndSampleCount samples');
        debugPrint('🔥 [EnduranceDisplay-$_instanceId] _showDownState() STARTING execution immediately');
        
        _showDownState();
        
        final executionEndTime = DateTime.now();
        final executionDuration = executionEndTime.difference(executionStartTime).inMilliseconds;
        debugPrint('🔥 [EnduranceDisplay-$_instanceId] _showDownState() COMPLETED execution in ${executionDuration}ms');
      },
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
    final showDownStartTime = DateTime.now();
    debugPrint('🎬 [EnduranceDisplay-$_instanceId] _showDownState() method ENTRY at ${showDownStartTime.millisecondsSinceEpoch}');
    
    // CRITICAL: Don't show DOWN state during rest phase
    if (_isInRestPhase) {
      debugPrint('⚠️ [EnduranceDisplay-$_instanceId] _showDownState() blocked - in rest phase');
      return;
    }
    
    debugPrint('🔄 [EnduranceDisplay-$_instanceId] _showDownState() - WORK TIMER COMPLETED - Entering DOWN state (${widget.currentValue?.toStringAsFixed(1)}kg)');
    setState(() {
      _isShowingDown = true;
      _isInHoldPhase = false;
      _remainingHoldTime = 0;
    });
    
    // === TEMPORAL DATA: Update phase to DOWN ===
    ref.read(trainingModeControllerProvider.notifier).updateEndurancePhase('down');
    
    // Show success gradient background
    Future(() {
      if (mounted) {
        ref.read(successGradientNotifierProvider.notifier).showSuccessGradient();
      }
    });
    
    final showDownEndTime = DateTime.now();
    final showDownDuration = showDownEndTime.difference(showDownStartTime).inMilliseconds;
    debugPrint('🎬 [EnduranceDisplay-$_instanceId] _showDownState() method COMPLETED in ${showDownDuration}ms');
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
    // === TEMPORAL DATA: Set rest skip event ===
    ref.read(trainingModeControllerProvider.notifier).addEnduranceSetRestSkipEvent();
    
    setState(() {
      _isInRestPhase = false;
      _remainingRestTime = 0;
      _currentRestType = RestType.none;
      _shouldShowInitialPull = true; // Ready for next set
      _repStartTriggered = false; // Reset to allow next REP_START event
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
    // === TEMPORAL DATA: Rep rest skip event ===
    ref.read(trainingModeControllerProvider.notifier).addEnduranceRepRestSkipEvent();
    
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
    // === TEMPORAL DATA: Rep skip event (during active phase) ===
    ref.read(trainingModeControllerProvider.notifier).addEnduranceRepSkipEvent();
    
    // Reset current active state
    setState(() {
      _isInHoldPhase = false;
      _isShowingDown = false;
      _isPostRestDown = false; // Reset post-rest flag
      _isFailedDown = false; // Reset failed flag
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

  void _transitionToNextPull() {
    // === TEMPORAL DATA: Update phase to REST (between pulls) ===
    ref.read(trainingModeControllerProvider.notifier).updateEndurancePhase('rest');
    
    setState(() {
      _isShowingDown = false;
      _isPostRestDown = false;
      _isFailedDown = false; // Reset failed flag
      _isInHoldPhase = false;
      _remainingHoldTime = 0;
      _currentRestType = RestType.none; // Reset rest type
      _shouldShowInitialPull = true; // Show PULL state
      _repStartTriggered = false; // Reset to allow next REP_START event
    });
    
    // Hide all gradients to show normal red training gradient from MainNavigationPage
    Future(() {
      if (mounted) {
        ref.read(successGradientNotifierProvider.notifier).hideSuccessGradient();
        // Always hide rest gradient to ensure clean transition to red training background
        ref.read(restGradientNotifierProvider.notifier).hideRestGradient();
      }
    });
  }

  void _completeHoldSequence() {
    setState(() {
      _isShowingDown = false;
      _isPostRestDown = false; // Reset flag
      _isFailedDown = false; // Reset failed flag
      _isInHoldPhase = false;
      _remainingHoldTime = 0;
    });
    
    // Hide success gradient background and complete rep after widget tree is done building
    Future(() {
      if (mounted) {
        ref.read(successGradientNotifierProvider.notifier).hideSuccessGradient();
        
        // === TEMPORAL DATA: Rep success event moved to immediate trigger point ===
        // (Now triggered immediately when user drops below 5kg in DOWN state)
        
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
            _repStartTriggered = false; // Reset to allow next REP_START event
          });
        }
      }
    });
  }

  RestType _determineRestType() {
    return EnduranceDisplayUtils.determineRestType(ref);
  }


  void _startRestBetweenReps() {
    final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    
    if (selectedProfile == null) return;
    
    // === TEMPORAL DATA: Update phase to REST ===
    ref.read(trainingModeControllerProvider.notifier).updateEndurancePhase('rest');
    
    // Skip rest phase if duration is 0
    if (selectedProfile.restDurationSeconds == 0) {
      setState(() {
        _shouldShowInitialPull = true;
        _repStartTriggered = false; // Reset to allow next REP_START event
      });
      return;
    }
    
    setState(() {
      // CRITICAL: Reset ALL hold-related state before starting rest
      _isInHoldPhase = false;
      _isShowingDown = false;
      _isPostRestDown = false; // Reset post-rest flag
      _isFailedDown = false; // Reset failed flag
      _remainingHoldTime = 0;
      // Start rest state
      _isInRestPhase = true;
      _currentRestType = RestType.betweenReps;
      _remainingRestTime = selectedProfile.restDurationSeconds;
    });
    
    // HIDE CHART: Signal that we're showing "LH IN X" / "RH IN X" countdown
    ref.read(enduranceCountdownVisibilityProvider.notifier).showCountdown();
    
    // Show rest gradient background (same blue as rest between sets)
    Future(() {
      if (mounted) {
        ref.read(restGradientNotifierProvider.notifier).showRestGradient();
      }
    });
    
    final restStartTime = DateTime.now();
    debugPrint('⏱️ [EnduranceDisplay-$_instanceId] Starting REST timer (${selectedProfile.restDurationSeconds}s) at ${restStartTime.millisecondsSinceEpoch}');
    
    _animationService.startRestTimer(
      duration: selectedProfile.restDurationSeconds,
      vsync: this,
      onTimerComplete: () {
        final restEndTime = DateTime.now();
        final actualRestDuration = restEndTime.difference(restStartTime).inMilliseconds;
        debugPrint('⏱️ [EnduranceDisplay-$_instanceId] REST timer CALLBACK fired after ${actualRestDuration}ms (expected ${selectedProfile.restDurationSeconds * 1000}ms)');
        _stopRestTimer();
      },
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
    
    // === TEMPORAL DATA: Update phase to REST ===
    ref.read(trainingModeControllerProvider.notifier).updateEndurancePhase('rest');
    
    // Skip rest phase if duration is 0
    if (selectedProfile.restBetweenSetsSeconds == 0) {
      setState(() {
        _shouldShowInitialPull = true;
        _repStartTriggered = false; // Reset to allow next REP_START event
      });
      return;
    }
    
    setState(() {
      // CRITICAL: Reset ALL hold-related state before starting rest
      _isInHoldPhase = false;
      _isShowingDown = false;
      _isPostRestDown = false; // Reset post-rest flag
      _isFailedDown = false; // Reset failed flag
      _remainingHoldTime = 0;
      // Start rest state
      _isInRestPhase = true;
      _currentRestType = RestType.betweenSets;
      _remainingRestTime = selectedProfile.restBetweenSetsSeconds;
    });
    
    // HIDE CHART: Signal that we're showing rest between sets countdown (same as rest between reps)
    ref.read(enduranceCountdownVisibilityProvider.notifier).showCountdown();
    
    // Show rest gradient background
    Future(() {
      if (mounted) {
        ref.read(restGradientNotifierProvider.notifier).showRestGradient();
      }
    });
    
    final restStartSampleCount = ref.read(trainingModeControllerProvider.notifier).hfDataCollectionService.getCurrentSampleCount();
    debugPrint('📈 [EnduranceDisplay-$_instanceId] REST START: $restStartSampleCount samples');
    
    final setRestStartTime = DateTime.now();
    debugPrint('⏱️ [EnduranceDisplay] Starting SET REST timer (${selectedProfile.restBetweenSetsSeconds}s) at ${setRestStartTime.millisecondsSinceEpoch}');
    
    _animationService.startRestTimer(
      duration: selectedProfile.restBetweenSetsSeconds,
      vsync: this,
      onTimerComplete: () {
        final setRestEndTime = DateTime.now();
        final actualSetRestDuration = setRestEndTime.difference(setRestStartTime).inMilliseconds;
        final restEndSampleCount = ref.read(trainingModeControllerProvider.notifier).hfDataCollectionService.getCurrentSampleCount();
        debugPrint('📈 [EnduranceDisplay-$_instanceId] REST END: $restEndSampleCount samples');
        debugPrint('⏱️ [EnduranceDisplay] SET REST timer CALLBACK fired after ${actualSetRestDuration}ms (expected ${selectedProfile.restBetweenSetsSeconds * 1000}ms)');
        _stopRestTimer();
      },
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
    // SHOW CHART: Rest timer ended, show chart normally
    ref.read(enduranceCountdownVisibilityProvider.notifier).hideCountdown();
    
    final currentValue = widget.currentValue ?? 0.0;
    debugPrint('🔄 [EnduranceDisplay] _stopRestTimer() - REST TIMER COMPLETED - transitioning from rest (${currentValue.toStringAsFixed(1)}kg)');
    
    // Check if user is generating force after rest period ends
    if (currentValue > 5.0) {
      // User is still pulling - show DOWN with gradient background
      setState(() {
        _isInRestPhase = false;
        _remainingRestTime = 0;
        _currentRestType = RestType.none;
        _isInHoldPhase = false;
        _isShowingDown = true; // Show DOWN state
        _isPostRestDown = true; // Mark as post-rest DOWN
        _remainingHoldTime = 0;
        _shouldShowInitialPull = false; // Don't show PULL since showing DOWN
      });
      
      // Show appropriate gradient for DOWN state based on context
      Future(() {
        if (mounted) {
          if (_currentRestType == RestType.betweenSets) {
            // Keep rest gradient (blue) for DOWN during rest between sets
            // This indicates user shouldn't be pulling during rest
            // Rest gradient is already showing, so no need to change it
          } else {
            // Show success gradient (green) for DOWN after rest between reps
            ref.read(successGradientNotifierProvider.notifier).showSuccessGradient();
          }
        }
      });
    } else {
      // User is not pulling - show normal PULL state
      setState(() {
        // CRITICAL: Completely reset ALL state when rest ends
        _isInRestPhase = false;
        _remainingRestTime = 0;
        _currentRestType = RestType.none;
        _isInHoldPhase = false;
        _isShowingDown = false;
        _isPostRestDown = false; // Reset post-rest flag
        _isFailedDown = false; // Reset failed flag
        _remainingHoldTime = 0;
        _shouldShowInitialPull = true; // Show PULL RH/LH
        _repStartTriggered = false; // Reset to allow next REP_START event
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
    if (currentValue < 5.0) {
      // === TEMPORAL DATA: Rep failed event (user released) ===
      ref.read(trainingModeControllerProvider.notifier).addEnduranceRepFailedEvent();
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
      // User is still pulling - show DOWN status and mark as failed
      setState(() {
        _isInHoldPhase = false;
        _isShowingDown = true;
        _isFailedDown = true; // Mark this as a failed DOWN state
        _remainingHoldTime = 0;
      });
      
      // === TEMPORAL DATA: Update phase to DOWN (failed) ===
      ref.read(trainingModeControllerProvider.notifier).updateEndurancePhase('down');
      
      // Show failure gradient background
      Future(() {
        if (mounted) {
          ref.read(successGradientNotifierProvider.notifier).showSuccessGradient();
        }
      });
    }
  }


  bool _isCurrentValueInTargetZone() {
    return EnduranceDisplayUtils.isCurrentValueInTargetZone(
      ref: ref,
      currentValue: widget.currentValue ?? 0.0,
      targetCalculationService: _targetCalculationService,
    );
  }

  String _getPullMessage(TargetHands targetHands) {
    return EnduranceDisplayUtils.getPullMessage(targetHands, ref);
  }






  @override
  Widget build(BuildContext context) {
    final enduranceProfileState = ref.watch(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    final trainingState = ref.watch(trainingModeControllerProvider);
    
    if (selectedProfile == null) {
      return const SizedBox.shrink();
    }
    
    // Don't show any endurance UI while training is starting (loading overlay is active)
    if (trainingState.isStarting) {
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