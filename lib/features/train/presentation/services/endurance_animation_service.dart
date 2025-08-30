import 'dart:async';
import 'package:flutter/material.dart';

/// Service for managing endurance training animations and timers
class EnduranceAnimationService {
  AnimationController? _animationController;
  AnimationController? _pulseAnimationController;
  Animation<double>? _depletionAnimation;
  Animation<double>? _pulseAnimation;
  Timer? _holdTimer;
  Timer? _gracePeriodTimer;
  Timer? _restTimer;
  
  bool _isAnimationPaused = false;
  bool _isInGracePeriod = false;
  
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
    debugPrint('🔍 [AnimationService] startHoldTimer() RECEIVED duration parameter: ${duration}s');
    debugPrint('🎬 [AnimationService] startHoldTimer() called - canceling existing ${_holdTimer != null ? "hold timer" : "no timer"}');
    
    _holdTimer?.cancel();
    _animationController?.stop();
    _animationController?.reset();
    
    // Create or update animation controller
    if (_animationController == null) {
      final durationObj = Duration(seconds: duration);
      debugPrint('🔍 [AnimationService] Creating NEW AnimationController with Duration: ${durationObj.inMilliseconds}ms (from ${duration}s)');
      _animationController = AnimationController(
        duration: durationObj,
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
    
    // Start discrete timer for countdown
    _holdTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isInTargetZone() && !_isAnimationPaused && !_isInGracePeriod) {
        onTimerTick(timer.tick);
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
    debugPrint('🎬 [AnimationService] startRestTimer() called - canceling existing ${_restTimer != null ? "rest" : ""}${_holdTimer != null ? " hold" : ""}${_gracePeriodTimer != null ? " grace" : ""} timers');
    
    // CRITICAL: Cancel ALL existing timers before starting rest
    _holdTimer?.cancel();
    _gracePeriodTimer?.cancel();
    _restTimer?.cancel();
    _animationController?.stop();
    _animationController?.reset();
    
    // Reset animation service state
    _isAnimationPaused = false;
    _isInGracePeriod = false;
    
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
      duration: const Duration(milliseconds: 300),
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
    
    // Stop pulse animation if running
    _pulseAnimationController?.stop();
    _pulseAnimationController?.reset();
  }

  /// Cancel all timers and dispose controllers
  void dispose() {
    debugPrint('🧹 [AnimationService] dispose() called - cleaning up ${_holdTimer != null ? "hold" : ""}${_gracePeriodTimer != null ? " grace" : ""}${_restTimer != null ? " rest" : ""} timers');
    
    _holdTimer?.cancel();
    _gracePeriodTimer?.cancel();
    _restTimer?.cancel();
    _animationController?.dispose();
    _pulseAnimationController?.dispose();
    
    debugPrint('🧹 [AnimationService] dispose() completed - all timers and controllers cleaned up');
  }
}