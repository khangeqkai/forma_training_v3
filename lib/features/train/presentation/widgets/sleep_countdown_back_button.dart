import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../device/domain/entities/device_sleep_state_entity.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';

class SleepCountdownBackButton extends ConsumerStatefulWidget {
  final VoidCallback? onPressed;
  final Color? iconColor;
  final Color? backgroundColor;
  final IconData icon;

  const SleepCountdownBackButton({
    super.key,
    this.onPressed,
    this.iconColor,
    this.backgroundColor,
    this.icon = Icons.arrow_back,
  });

  @override
  ConsumerState<SleepCountdownBackButton> createState() => _SleepCountdownBackButtonState();
}

class _SleepCountdownBackButtonState extends ConsumerState<SleepCountdownBackButton>
    with TickerProviderStateMixin {
  Timer? _countdownTimer;
  late AnimationController _progressController;
  late AnimationController _colorController;
  
  DeviceSleepState? _currentSleepState;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _colorController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _startCountdownTimer();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _progressController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  void _startCountdownTimer() {
    _countdownTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (mounted) {
        _updateSleepState();
      }
    });
    
    // Initial update
    _updateSleepState();
  }

  void _updateSleepState() {
    final trainingController = ref.read(trainingModeControllerProvider.notifier);
    final newSleepState = trainingController.getCurrentSleepState();
    
    // Check if state has changed or if availability status changed
    final stateChanged = newSleepState != _currentSleepState;
    final availabilityChanged = newSleepState?.isBackButtonAvailable != _currentSleepState?.isBackButtonAvailable;
    
    if (stateChanged || availabilityChanged) {
      setState(() {
        _currentSleepState = newSleepState;
      });
      
      if (newSleepState != null) {
        // Update progress animation (from full to empty)
        final progress = (newSleepState.remainingBackButtonTime.inMilliseconds / 
            newSleepState.allowedBackButtonWindow.inMilliseconds).clamp(0.0, 1.0);
        _progressController.animateTo(progress);
        
        // Update color animation based on availability
        if (newSleepState.isBackButtonAvailable) {
          _colorController.reverse(); // Move to enabled state
        } else {
          _colorController.forward(); // Move to disabled state
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = ResponsiveUtils.isSmallMobile(context);
    final buttonSize = isSmallScreen ? 45.0 : 50.0;
    final iconSize = ResponsiveUtils.responsiveIconSize(context, isSmallScreen ? 20.0 : 24.0);
    final colorScheme = Theme.of(context).colorScheme;
    
    final isEnabled = _currentSleepState?.isBackButtonAvailable ?? true;
    
    // Color animations
    final enabledColor = widget.backgroundColor ?? colorScheme.surface;
    final disabledColor = colorScheme.outline.withValues(alpha: 0.2); // Very distinct greyed out background
    
    final enabledIconColor = widget.iconColor ?? colorScheme.onSurface;
    final disabledIconColor = enabledIconColor.withValues(alpha: 0.05); // Almost invisible (95% transparent)
    
    // Progress ring colors
    final progressColor = colorScheme.secondaryContainer; // FF6B35 orange
    final progressDisabledColor = colorScheme.outline.withValues(alpha: 0.3);

    return AnimatedBuilder(
      animation: _colorController,
      builder: (context, child) {
        final currentBackgroundColor = ColorTween(
          begin: enabledColor,
          end: disabledColor,
        ).animate(_colorController).value;
        
        return Container(
          width: buttonSize,
          height: buttonSize,
          decoration: BoxDecoration(
            color: currentBackgroundColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
      child: Stack(
        children: [
          // Circular progress indicator
          if (_currentSleepState != null)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _progressController,
                builder: (context, child) {
                  return CircularProgressIndicator(
                    value: _progressController.value,
                    strokeWidth: 3.0,
                    backgroundColor: colorScheme.outline.withValues(alpha: 0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isEnabled 
                        ? progressColor
                        : progressDisabledColor,
                    ),
                  );
                },
              ),
            ),
          
          // Main button
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: isEnabled ? (widget.onPressed ?? () => Navigator.of(context).maybePop()) : null,
                child: Center(
                  child: AnimatedBuilder(
                    animation: _colorController,
                    builder: (context, child) {
                      final currentIconColor = ColorTween(
                        begin: enabledIconColor,
                        end: disabledIconColor,
                      ).animate(_colorController).value;
                      
                      return Icon(
                        widget.icon,
                        color: currentIconColor,
                        size: iconSize,
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
        );
      },
    );
  }
}