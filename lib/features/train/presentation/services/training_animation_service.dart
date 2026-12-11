import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Service for managing training animations and timers
/// Animation service used by structured training sessions
class TrainingAnimationService {
  AnimationController? _animationController;
  AnimationController? _pulseAnimationController;
  Animation<double>? _depletionAnimation;
  Animation<double>? _pulseAnimation;
  Timer? _holdTimer;
  Timer? _gracePeriodTimer;
  Timer? _restTimer;

  bool _isAnimationPaused = false;
  bool _isInGracePeriod = false;

  /// No reading is arriving: the hold neither counts nor drains.
  bool _isWaitingForData = false;

  // Track actual time spent in target zone
  int _elapsedTimeInZone = 0;
  
  // Getters for accessing animation states
  bool get isAnimationPaused => _isAnimationPaused;
  bool get isInGracePeriod => _isInGracePeriod;
  Animation<double>? get depletionAnimation => _depletionAnimation;
  Animation<double>? get pulseAnimation => _pulseAnimation;
  
  /// Initialize animation controllers
  void initializeControllers(TickerProvider vsync) {
    // Animation controllers will be created as needed
  }
  
  /// Start hold timer with animation
  void startHoldTimer({
    required int duration,
    required TickerProvider vsync,
    required VoidCallback onTimerComplete,
    required Function(int) onTimerTick,
    required bool Function() isInTargetZone,
  }) {
    _holdTimer?.cancel();
    _animationController?.stop();
    _animationController?.reset();

    // Reset elapsed time counter
    _elapsedTimeInZone = 0;

    // Create or update animation controller
    if (_animationController == null) {
      _animationController = AnimationController(
        duration: Duration(seconds: duration),
        vsync: vsync,
      );

      _depletionAnimation = Tween<double>(
        begin: 1.0,
        end: 0.0,
      ).animate(CurvedAnimation(
        parent: _animationController!,
        curve: Curves.linear,
      ));
    } else {
      _animationController!.duration = Duration(seconds: duration);
      _animationController!.reset();
    }

    // Start the smooth animation
    _animationController!.forward();

    // Start discrete timer for countdown - tracks actual time IN zone
    _holdTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isInTargetZone() &&
          !_isAnimationPaused &&
          !_isInGracePeriod &&
          !_isWaitingForData) {
        _elapsedTimeInZone++;
        onTimerTick(_elapsedTimeInZone);

        // Check if duration reached - call completion callback
        if (_elapsedTimeInZone >= duration) {
          timer.cancel();
          onTimerComplete();
        }
      }
    });
  }
  
  /// Start rest timer with animation
  void startRestTimer({
    required int duration,
    required TickerProvider vsync,
    required VoidCallback onTimerComplete,
    required Function(int) onTimerTick,
  }) {
    // CRITICAL: Cancel ALL existing timers before starting rest
    _holdTimer?.cancel();
    _gracePeriodTimer?.cancel();
    _restTimer?.cancel();
    _animationController?.stop();
    _animationController?.reset();

    // Reset animation service state
    _isAnimationPaused = false;
    _isInGracePeriod = false;
    _elapsedTimeInZone = 0;
    
    // Create or update animation controller for rest duration
    if (_animationController == null) {
      _animationController = AnimationController(
        duration: Duration(seconds: duration),
        vsync: vsync,
      );
      
      _depletionAnimation = Tween<double>(
        begin: 1.0,
        end: 0.0,
      ).animate(CurvedAnimation(
        parent: _animationController!,
        curve: Curves.linear,
      ));
    } else {
      _animationController!.duration = Duration(seconds: duration);
      _animationController!.reset();
    }
    
    // Start the smooth animation
    _animationController!.forward();
    
    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      onTimerTick(timer.tick);
      if (timer.tick >= duration) {
        timer.cancel();
        onTimerComplete();
      }
    });
  }
  
  /// Start grace period with configurable duration
  void startGracePeriod(VoidCallback onGracePeriodEnd, TickerProvider vsync, {int gracePeriodSeconds = 3}) {
    _isInGracePeriod = true;
    
    // Pause animation and start pulsing
    if (_animationController != null) {
      _animationController!.stop();
      _isAnimationPaused = true;
    }
    startPulseAnimation(vsync);
    
    // Start configurable grace period timer
    _gracePeriodTimer = Timer(Duration(seconds: gracePeriodSeconds), () {
      _isInGracePeriod = false;
      _isAnimationPaused = false;
      stopPulseAnimation();
      onGracePeriodEnd();
    });
  }
  
  /// Cancel grace period
  void cancelGracePeriod() {
    _gracePeriodTimer?.cancel();
    _isInGracePeriod = false;
  }
  
  /// Freeze the hold while no reading arrives: with no reading the app
  /// cannot know the user is still on target, so no hold time is credited.
  /// A grace period running is dropped.
  void pauseForMissingData() {
    if (_isWaitingForData) return;
    _isWaitingForData = true;
    _gracePeriodTimer?.cancel();
    _isInGracePeriod = false;
    stopPulseAnimation();
    // The controller also drains the rest countdown, which keeps running
    if (_holdTimer?.isActive == true) {
      _animationController?.stop();
      _isAnimationPaused = true;
    }
  }

  /// Readings are back. The hold stays frozen until the caller has seen
  /// where the force is: [resumeAnimation] when on target, a fresh grace
  /// period when under it.
  void resumeAfterMissingData() {
    _isWaitingForData = false;
  }

  /// Resume animation after grace period
  void resumeAnimation() {
    if (_animationController != null && _isAnimationPaused) {
      _animationController!.forward();
      _isAnimationPaused = false;
      stopPulseAnimation();
    }
  }
  
  /// Start pulse animation
  void startPulseAnimation(TickerProvider vsync) {
    _pulseAnimationController?.dispose();
    _pulseAnimationController = AnimationController(
      duration: AppDurations.medium,
      vsync: vsync,
    );
    
    _pulseAnimation = Tween<double>(
      begin: 0.1,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _pulseAnimationController!,
      curve: Curves.easeInOut,
    ));
    
    _pulseAnimationController!.repeat(reverse: true);
  }
  
  /// Stop pulse animation
  void stopPulseAnimation() {
    if (_pulseAnimationController != null) {
      _pulseAnimationController!.stop();
      _pulseAnimationController!.dispose();
      _pulseAnimationController = null;
      _pulseAnimation = null;
    }
  }
  
  /// Stops the hold countdown for good: the rep failed, so no further time in
  /// the zone may count towards it.
  void cancelHoldTimer() {
    _holdTimer?.cancel();
    _animationController?.stop();
    _isAnimationPaused = false;
  }

  /// Cancel all timers without disposing controllers (safe for reuse)
  void cancelAllTimers() {
    _holdTimer?.cancel();
    _gracePeriodTimer?.cancel();
    _restTimer?.cancel();
    _animationController?.stop();
    _animationController?.reset();

    // Reset state flags
    _isAnimationPaused = false;
    _isInGracePeriod = false;
    _isWaitingForData = false;

    // Reset elapsed time counter
    _elapsedTimeInZone = 0;

    // Stop pulse animation if running
    _pulseAnimationController?.stop();
    _pulseAnimationController?.reset();
  }

  /// Capture current animation state for background pause/resume
  Map<String, dynamic> captureAnimationState() {
    final Map<String, dynamic> state = {
      'isAnimationPaused': _isAnimationPaused,
      'isInGracePeriod': _isInGracePeriod,
      'hasActiveHoldTimer': _holdTimer?.isActive ?? false,
      'hasActiveRestTimer': _restTimer?.isActive ?? false,
      'hasActiveGracePeriodTimer': _gracePeriodTimer?.isActive ?? false,
    };
    
    // Capture animation controller state if it exists
    if (_animationController != null) {
      state['animationValue'] = _animationController!.value;
      state['animationStatus'] = _animationController!.status.toString();
      state['animationDuration'] = _animationController!.duration?.inSeconds;
    }
    
    // Capture pulse animation state if it exists
    if (_pulseAnimationController != null) {
      state['pulseAnimationActive'] = true;
      state['pulseAnimationValue'] = _pulseAnimationController!.value;
    } else {
      state['pulseAnimationActive'] = false;
    }
    
    return state;
  }
  
  /// Pause all active timers for background pause
  void pauseAllTimers() {
    // Cancel all active timers
    _holdTimer?.cancel();
    _gracePeriodTimer?.cancel();
    _restTimer?.cancel();
    
    // Stop animations but don't dispose (for resume)
    _animationController?.stop();
    _pulseAnimationController?.stop();
  }
  
  /// Resume timers from captured state for background resume
  void resumeTimersFromState(Map<String, dynamic> state, TickerProvider vsync) {
    // Restore basic state flags
    _isAnimationPaused = state['isAnimationPaused'] ?? false;
    _isInGracePeriod = state['isInGracePeriod'] ?? false;
    
    // Restore animation controller if it had state
    if (state.containsKey('animationDuration') && state['animationDuration'] != null) {
      final duration = state['animationDuration'] as int;
      final value = state['animationValue'] ?? 0.0;
      
      // Recreate animation controller with preserved state
      _animationController?.dispose();
      _animationController = AnimationController(
        duration: Duration(seconds: duration),
        vsync: vsync,
      );
      
      _depletionAnimation = Tween<double>(
        begin: 1.0,
        end: 0.0,
      ).animate(CurvedAnimation(
        parent: _animationController!,
        curve: Curves.linear,
      ));
      
      // Restore animation progress
      _animationController!.value = value;
      
      // Resume animation if it was running
      if (!_isAnimationPaused && state['animationStatus']?.contains('forward') == true) {
        _animationController!.forward();
      }
    }
    
    // Restore pulse animation if it was active
    if (state['pulseAnimationActive'] == true) {
      startPulseAnimation(vsync);
      if (state.containsKey('pulseAnimationValue')) {
        _pulseAnimationController?.value = state['pulseAnimationValue'];
      }
    }
    
    // Note: Timer restoration needs to be handled by the calling widget
    // as it requires callback functions and remaining duration calculation
  }
  
  /// Restore animation state from pause (called by widget)
  void restoreAnimationState(Map<String, dynamic> state, TickerProvider vsync) {
    resumeTimersFromState(state, vsync);
  }

  /// Cancel all timers and dispose controllers
  void dispose() {
    _holdTimer?.cancel();
    _gracePeriodTimer?.cancel();
    _restTimer?.cancel();
    _animationController?.dispose();
    _pulseAnimationController?.dispose();
  }
}