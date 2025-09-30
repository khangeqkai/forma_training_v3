import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/theme/mobile_alignment_constants.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../home/presentation/widgets/device_pairing_dialog.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../../device/domain/entities/device_connection_state.dart';
import '../controllers/endurance_profile_controller.dart';
import '../../domain/entities/endurance_profile_entity.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../providers/endurance_session_providers.dart';
import '../widgets/centralized_real_time_force_chart.dart';
import '../widgets/training_title_overlay_widget.dart';
import '../widgets/coming_soon_content_widget.dart';
import '../widgets/max_pull_hand_indicators_widget.dart';
import '../widgets/sustainable_force_hand_indicators_widget.dart';
import '../widgets/endurance_hand_indicators_widget.dart';
import '../widgets/max_pull_value_display_widget.dart';
import '../widgets/endurance_training_display_widget.dart';
import '../widgets/endurance_effort_display_widget.dart';
import '../widgets/end_max_pull_session_dialog.dart';
import '../widgets/end_endurance_session_dialog.dart';
import '../utils/training_session_utils.dart';
import 'max_pull_session_save_page.dart';
import 'sustainable_force_session_save_page.dart';
import 'endurance_session_save_page.dart';
import '../../../navigation/presentation/controllers/navigation_controller.dart';
import '../../../navigation/domain/entities/navigation_state.dart';

class TrainingSessionPage extends ConsumerStatefulWidget {
  final String trainingType;
  final bool returnToTrainings;
  final String? preferredDeviceId;
  final TargetHands? targetHands;

  const TrainingSessionPage({
    super.key,
    required this.trainingType,
    this.returnToTrainings = false,
    this.preferredDeviceId,
    this.targetHands,
  });

  @override
  ConsumerState<TrainingSessionPage> createState() =>
      _TrainingSessionPageState();
}

class _TrainingSessionPageState extends ConsumerState<TrainingSessionPage> with WidgetsBindingObserver {
  bool _trainingStarted = false;
  bool _hasReachedThreshold = false; // For both max_pull and playground
  bool _isInitializing = true; // Prevent display flicker during initialization
  bool _hasCheckedForUnsavedSession = false; // Prevent multiple checks

  @override
  void initState() {
    super.initState();
    
    // Add app lifecycle observer to detect when app resumes
    WidgetsBinding.instance.addObserver(this);
    
    // Check if there's an unsaved session first
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkForUnsavedSession();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // Reset flag when widget dependencies change (returning from background)
    _hasCheckedForUnsavedSession = false;
  }

  /// Check for unsaved session and navigate to save page if found
  void _checkForUnsavedSession() {
    if (_hasCheckedForUnsavedSession) return;
    
    final trainingController = ref.read(trainingModeControllerProvider.notifier);
    
    if (trainingController.hasUnsavedSession()) {
      _hasCheckedForUnsavedSession = true;
      _navigateToSavePage();
    } else {
      _hasCheckedForUnsavedSession = true;
      _startTrainingImmediately();
    }
  }

  @override
  void dispose() {
    // Remove app lifecycle observer
    WidgetsBinding.instance.removeObserver(this);
    
    // Stop training mode when leaving the page - do this synchronously without ref
    if (_trainingStarted) {
      // Note: Cannot use ref.read() in dispose as widget is already disposed
      // The actual cleanup will be handled by the training controller's dispose
      _trainingStarted = false;
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      // App going to background - handle based on training type
      _handleAppGoingToBackground();
    } else if (state == AppLifecycleState.resumed) {
      // App returning from background - handle based on training type and pause state
      _handleAppReturningFromBackground();
    }
  }

  /// Handle app going to background - different behavior per training type
  void _handleAppGoingToBackground() {
    if (!_trainingStarted) return;

    final trainingController = ref.read(trainingModeControllerProvider.notifier);
    
    if (widget.trainingType == 'max_pull') {
      // Max pull: Pause training for potential resume
      debugPrint('📱 [TrainingSessionPage] Max pull going to background - pausing training');
      trainingController.pauseMaxPullTraining();
    } else if (widget.trainingType == 'endurance') {
      // NEW: Endurance also uses pause/resume now (same as max pull)
      debugPrint('📱 [TrainingSessionPage] Endurance going to background - pausing training');
      trainingController.pauseEnduranceTraining();
    }
    // Other training types: no special handling needed
  }

  /// Handle app returning from background - smart resume or navigation
  void _handleAppReturningFromBackground() {
    final trainingState = ref.read(trainingModeControllerProvider);
    
    if (widget.trainingType == 'max_pull' && trainingState.isBackgroundPaused) {
      // Max pull was paused - try to resume or navigate to save page
      debugPrint('📱 [TrainingSessionPage] Max pull resuming from background');
      _handleMaxPullBackgroundResume();
    } else if (widget.trainingType == 'endurance' && trainingState.isBackgroundPaused) {
      // NEW: Endurance was paused - try to resume or navigate to save page
      debugPrint('📱 [TrainingSessionPage] Endurance resuming from background');
      _handleEnduranceBackgroundResume();
    } else {
      // For other types: check for unsaved session (existing behavior)
      _hasCheckedForUnsavedSession = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkForUnsavedSession();
      });
    }
  }

  /// Handle max pull resume from background
  void _handleMaxPullBackgroundResume() async {
    final trainingController = ref.read(trainingModeControllerProvider.notifier);
    
    // Check if background duration is too long
    if (trainingController.isBackgroundDurationTooLong()) {
      debugPrint('⏰ [TrainingSessionPage] Background duration too long - going to save page');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigateToSavePage();
      });
      return;
    }

    // Get current device for resume attempt
    final deviceState = ref.read(deviceControllerProvider);
    final connectedDevice = deviceState.connectedDevices.isNotEmpty
        ? deviceState.connectedDevices.first
        : null;

    if (connectedDevice == null) {
      debugPrint('📱 [TrainingSessionPage] No connected device - showing pairing dialog');
      // Show pairing dialog automatically when device is disconnected
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: true,
            builder: (BuildContext context) => const DevicePairingDialog(),
          );
        }
      });
      return;
    }

    try {
      // Try to resume training
      await trainingController.resumeMaxPullTraining(connectedDevice.id);
      debugPrint('▶️ [TrainingSessionPage] Max pull training resumed successfully');
    } catch (e) {
      debugPrint('❌ [TrainingSessionPage] Failed to resume training: $e');
      // Resume failed - let user handle via existing UI patterns
      // (pairing dialog, back button, etc.)
    }
  }

  /// Handle endurance resume from background
  void _handleEnduranceBackgroundResume() async {
    final trainingController = ref.read(trainingModeControllerProvider.notifier);
    
    // Check if background duration is too long
    if (trainingController.isBackgroundDurationTooLong()) {
      debugPrint('⏰ [TrainingSessionPage] Background duration too long - going to save page');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigateToSavePage();
      });
      return;
    }

    // Get current device for resume attempt
    final deviceState = ref.read(deviceControllerProvider);
    final connectedDevice = deviceState.connectedDevices.isNotEmpty
        ? deviceState.connectedDevices.first
        : null;

    if (connectedDevice == null) {
      debugPrint('📱 [TrainingSessionPage] No connected device - showing pairing dialog');
      // Show pairing dialog automatically when device is disconnected
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: true,
            builder: (BuildContext context) => const DevicePairingDialog(),
          );
        }
      });
      return;
    }

    try {
      // Try to resume endurance training
      await trainingController.resumeEnduranceTraining(connectedDevice.id);
      debugPrint('▶️ [TrainingSessionPage] Endurance training resumed successfully');
    } catch (e) {
      debugPrint('❌ [TrainingSessionPage] Failed to resume endurance training: $e');
      // Resume failed - let user handle via existing UI patterns
      // (pairing dialog, back button, etc.)
    }
  }

  /// Navigate to appropriate save page based on training type and unsaved session
  void _navigateToSavePage() {
    final trainingController = ref.read(trainingModeControllerProvider.notifier);
    final unsavedSession = trainingController.getUnsavedSession();
    
    if (unsavedSession == null) return;
    
    // Determine save page based on training type from unsaved session
    Widget savePage;
    if (widget.trainingType == 'max_pull') {
      savePage = MaxPullSessionSavePage(
        returnToTrainings: widget.returnToTrainings,
        preferredDeviceId: widget.preferredDeviceId,
      );
    } else if (widget.trainingType == 'sustainable_force') {
      savePage = SustainableForceSessionSavePage(
        returnToTrainings: widget.returnToTrainings,
        preferredDeviceId: widget.preferredDeviceId,
      );
    } else if (widget.trainingType == 'endurance') {
      savePage = EnduranceSessionSavePage(
        returnToTrainings: widget.returnToTrainings,
        preferredDeviceId: widget.preferredDeviceId,
      );
    } else {
      // Unknown training type, discard session and exit
      trainingController.discardUnsavedSession();
      if (mounted) Navigator.of(context).pop();
      return;
    }
    
    // Navigate to save page
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => savePage),
      );
    }
  }

  /// Handle tare calibration request from training display tap
  void _handleTareCalibration() async {
    final trainingController = ref.read(trainingModeControllerProvider.notifier);
    
    try {
      await trainingController.performTareCalibration();
    } catch (e) {
      // Error is already handled by the controller, but we could show a snackbar here if needed
      debugPrint('Tare calibration failed: $e');
    }
  }

  void _setEnduranceHandSelection() {
    final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    
    if (selectedProfile != null) {
      final trainingController = ref.read(trainingModeControllerProvider.notifier);
      
      switch (selectedProfile.targetHands) {
        case TargetHands.left:
          trainingController.selectHand(HandSelection.left);
          break;
        case TargetHands.right:
          trainingController.selectHand(HandSelection.right);
          break;
        case TargetHands.both:
          trainingController.selectHand(HandSelection.right); // Default to right for both
          break;
      }
    }
  }

  void _setMaxPullHandSelection(TargetHands targetHands) {
    final trainingController = ref.read(trainingModeControllerProvider.notifier);
    
    switch (targetHands) {
      case TargetHands.left:
        trainingController.selectHand(HandSelection.left);
        break;
      case TargetHands.right:
        trainingController.selectHand(HandSelection.right);
        break;
      case TargetHands.both:
        trainingController.selectHand(HandSelection.right); // Default to right for both
        break;
    }
  }

  void _startTrainingImmediately() {
    // Delay provider modification to avoid widget tree building conflict
    Future(() async {
      if (mounted) {
        // Set hand selection first, then start training
        if (widget.trainingType == 'max_pull' || widget.trainingType == 'sustainable_force') {
          if (widget.targetHands != null) {
            _setMaxPullHandSelection(widget.targetHands!);
            // Add small delay to ensure state update propagates
            await Future.delayed(const Duration(milliseconds: 50));
          } else {
            ref.read(trainingModeControllerProvider.notifier).selectHand(HandSelection.right);
            await Future.delayed(const Duration(milliseconds: 50));
          }
          // Start training for max_pull and sustainable_force
          await _startTrainingMode();
        } else if (widget.trainingType == 'endurance') {
          // For endurance, only set hand selection - training is already started from profile page
          _setEnduranceHandSelection();
          _trainingStarted = true; // Mark as started since it was initialized from profile page
        } else {
          // Start training for other modes
          await _startTrainingMode();
        }
        
        // Mark initialization complete to stop showing loading state
        if (mounted) {
          setState(() {
            _isInitializing = false;
          });
        }
      }
    });
  }

  Future<void> _startTrainingMode() async {
    final deviceState = ref.read(deviceControllerProvider);
    final connectedDevice = deviceState.connectedDevices.isNotEmpty
        ? deviceState.connectedDevices.first
        : null;

    if (connectedDevice != null) {
      try {
        final trainingController =
            ref.read(trainingModeControllerProvider.notifier);
        await trainingController.initializeWithDevice(connectedDevice.id);
        await trainingController.startTrainingMode(connectedDevice.id, trainingType: widget.trainingType);
        _trainingStarted = true;
      } catch (e) {
        // Handle error silently
      }
    }
  }

  Future<void> _stopTrainingMode() async {
    if (!mounted) return;
    
    try {
      // Always try to stop, even if state says it's not active
      final trainingController =
          ref.read(trainingModeControllerProvider.notifier);
      await trainingController.stopTrainingMode(force: true);
      _trainingStarted = false;
    } catch (e) {
      // Handle error silently
    }
  }


  /// Check if force is over 5kg (actively pulling)
  bool _isForceHigh() {
    // During endurance rest periods, ignore BLE data completely
    if (widget.trainingType == 'endurance') {
      final isCountdownVisible = ref.read(enduranceCountdownVisibilityProvider);
      if (isCountdownVisible) {
        return false; // Never consider force high during rest periods
      }
    }
    
    final trainingState = ref.read(trainingModeControllerProvider);
    final currentValue = trainingState.currentSession?.currentValue ?? 0.0;
    return currentValue > 5.0;
  }

  /// Check if we should hide the chart during endurance rest periods (RH/LH IN X)
  bool _shouldHideChartDuringRest() {
    if (widget.trainingType != 'endurance') return false;
    
    // Use provider to track countdown visibility
    final isCountdownVisible = ref.watch(enduranceCountdownVisibilityProvider);
    return isCountdownVisible;
  }

  /// Determine if skip button should be disabled based on current endurance state
  bool _isSkipButtonDisabled() {
    return _isForceHigh(); // Disable when force is high
  }

  Future<void> _handleBackNavigation() async {
    // For max_pull and sustainable_force training, show confirmation dialog first
    if (widget.trainingType == 'max_pull' || widget.trainingType == 'sustainable_force') {
      if (mounted) {
        final shouldEnd = await showDialog<bool>(
          context: context,
          builder: (context) => const EndMaxPullSessionDialog(),
        );
        
        // If user confirmed (Yes), check if there's a session to save
        if (shouldEnd == true) {
          if (_trainingStarted) {
            // Stop training and preserve session
            await _stopTrainingMode();
          }
          if (mounted) {
            // Check if there's actually a session to save
            final trainingState = ref.read(trainingModeControllerProvider);
            if (trainingState.unsavedSession != null) {
              // User actually trained - navigate to appropriate save page
              Widget savePage;
              if (widget.trainingType == 'max_pull') {
                savePage = MaxPullSessionSavePage(
                  returnToTrainings: widget.returnToTrainings,
                  preferredDeviceId: widget.preferredDeviceId,
                );
              } else {
                // sustainable_force
                savePage = SustainableForceSessionSavePage(
                  returnToTrainings: widget.returnToTrainings,
                  preferredDeviceId: widget.preferredDeviceId,
                );
              }
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => savePage),
              );
            } else {
              // No session to save - just exit directly
              Navigator.of(context).pop();
            }
          }
        }
        // If user selected No or dismissed dialog, do nothing (stay in session)
      }
    } else if (widget.trainingType == 'endurance') {
      // For endurance training, show confirmation dialog first
      if (mounted) {
        final shouldEnd = await showDialog<bool>(
          context: context,
          builder: (context) => const EndEnduranceSessionDialog(),
        );
        
        // If user confirmed (Yes), check if there's a session to save
        if (shouldEnd == true) {
          if (_trainingStarted) {
            // Stop training and preserve session
            await _stopTrainingMode();
          }
          if (mounted) {
            // Check if there's actually a session to save
            final trainingState = ref.read(trainingModeControllerProvider);
            if (trainingState.unsavedSession != null) {
              // User actually trained - navigate to save page
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => EnduranceSessionSavePage(
                    returnToTrainings: widget.returnToTrainings,
                    preferredDeviceId: widget.preferredDeviceId,
                  ),
                ),
              );
            } else {
              // No session to save - just exit directly
              Navigator.of(context).pop();
            }
          }
        }
        // If user selected No or dismissed dialog, do nothing (stay in session)
      }
    } else {
      // Stop training mode completely for other training types
      if (_trainingStarted) {
        // Manual stop - no lifecycle reset needed in simplified approach
        await _stopTrainingMode();
      }
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen for device connection changes to handle paused max pull training resume
    ref.listen<DeviceConnectionState>(deviceControllerProvider, (previous, current) {
      // Check if we're in max pull paused state and a device just connected
      // Handle automatic resume for both max_pull and endurance when device reconnects
      if (widget.trainingType == 'max_pull' || widget.trainingType == 'endurance') {
        final trainingState = ref.read(trainingModeControllerProvider);
        
        if (trainingState.isBackgroundPaused && 
            current.connectedDevices.isNotEmpty && 
            (previous?.connectedDevices.isEmpty ?? true)) {
          
          // Device just connected while in paused state - attempt to resume
          debugPrint('📱 [TrainingSessionPage] Device connected during ${widget.trainingType} pause - attempting resume');
          
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            if (mounted) {
              final connectedDevice = current.connectedDevices.first;
              try {
                final trainingController = ref.read(trainingModeControllerProvider.notifier);
                if (widget.trainingType == 'max_pull') {
                  await trainingController.resumeMaxPullTraining(connectedDevice.id);
                } else if (widget.trainingType == 'endurance') {
                  await trainingController.resumeEnduranceTraining(connectedDevice.id);
                }
                debugPrint('▶️ [TrainingSessionPage] Auto-resumed ${widget.trainingType} training after device connection');
              } catch (e) {
                debugPrint('❌ [TrainingSessionPage] Failed to auto-resume ${widget.trainingType} training: $e');
              }
            }
          });
        }
      }
    });

    // Listen for device sleep scenario and navigate to add_page for both training types
    ref.listen<TrainingModeState>(trainingModeControllerProvider, (previous, current) {
      // Check if device went to sleep while app was in background (timer-based only)
      if (current.errorMessage != null && 
          current.errorMessage!.contains('Device went to sleep while app was in background')) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Navigator.of(context).popUntil((route) => route.isFirst);
            ref.read(navigationControllerProvider.notifier).changeTab(AppTab.add);
          }
        });
      }
      
      // Check for endurance training completion
      if (widget.trainingType == 'endurance') {
        
        // Check for completion flag first (immediate detection)
        if (current.enduranceTrainingCompleted && !(previous?.enduranceTrainingCompleted ?? false)) {
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            if (mounted) {
              final navigator = Navigator.of(context);
              // Navigate to save page when endurance training completes
              if (_trainingStarted) {
                await _stopTrainingMode();
              }
              if (mounted) {
                navigator.push(
                  MaterialPageRoute(
                    builder: (context) => EnduranceSessionSavePage(
                      returnToTrainings: widget.returnToTrainings,
                      preferredDeviceId: widget.preferredDeviceId,
                    ),
                  ),
                ).then((_) async {
                  // When returning from save page after completion, check if training was saved/discarded
                  if (mounted) {
                    final trainingState = ref.read(trainingModeControllerProvider);
                    if (!trainingState.isTrainingActive) {
                      // Training was stopped/saved, exit to previous page
                      navigator.pop();
                    }
                    // No need to resume training after completion - it's already done
                  }
                });
              }
            }
          });
        }
      }
    });

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          await _handleBackNavigation();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Consumer(
          builder: (context, ref, child) {
            final trainingState = ref.watch(trainingModeControllerProvider);
            final currentValue = trainingState.currentSession?.currentValue;
            
            // Check if threshold reached and update state (for max_pull, sustainable_force, playground, and endurance)
            if (currentValue != null && currentValue >= 0.5 && !_hasReachedThreshold &&
                (widget.trainingType == 'max_pull' || widget.trainingType == 'sustainable_force' || widget.trainingType == 'playground' || widget.trainingType == 'endurance')) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  setState(() {
                    _hasReachedThreshold = true;
                  });
                }
              });
            }
            
            return AnimatedContainer(
              duration: const Duration(milliseconds: 500), // Smooth transition
              curve: Curves.easeInOut,
              decoration: TrainingSessionUtils.getBackgroundDecoration(
                context, 
                widget.trainingType,
                ref: ref,
              ),
              child: Stack(
                children: [
                  // Red overlay that fades out for max_pull, sustainable_force, playground, and endurance
                  if (widget.trainingType == 'max_pull' || widget.trainingType == 'sustainable_force' || widget.trainingType == 'playground' || widget.trainingType == 'endurance')
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 1000),
                      curve: Curves.easeInOut,
                      opacity: _hasReachedThreshold ? 0.0 : 1.0,
                      child: Container(
                        width: double.infinity,
                        height: double.infinity,
                        color: Theme.of(context).colorScheme.inverseSurface, // FF5449 overlay
                      ),
                    ),
                  // Main content
                  SafeArea(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal:
                            ResponsiveUtils.responsiveSpacing(context, 24.0), // AppSpacing.pageContent
                      ),
                      child: _isInitializing && (widget.trainingType == 'playground' || widget.trainingType == 'max_pull' || widget.trainingType == 'sustainable_force')
                          ? _buildInitializingContent()
                          : widget.trainingType == 'playground'
                          ? _buildPlaygroundContent()
                          : widget.trainingType == 'max_pull'
                          ? _buildMaxPullContent()
                          : widget.trainingType == 'sustainable_force'
                          ? _buildSustainableForceContent()
                          : widget.trainingType == 'endurance'
                          ? _buildEnduranceContent()
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                    height: ResponsiveUtils.responsiveSpacing(
                                        context, 24.0)), // AppSpacing.pageContent

                                // Header section - adjusted for back button space
                                Padding(
                                  padding: EdgeInsets.only(
                                    left: ResponsiveUtils.responsiveSpacing(
                                        context, 56.0), // AppSpacing.buttonSpace - Space for back button
                                  ),
                                  child: Text(
                                    'Training', // TrainingStrings.titles[widget.trainingType] ?? AppStrings.training,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                          color:
                                              Theme.of(context).colorScheme.primary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 20.0 * // AppFontSizes.lg
                                              ResponsiveUtils.responsiveFontScale(
                                                  context),
                                          height: 1.0,
                                        ),
                                  ),
                                ),

                                SizedBox(
                                    height: ResponsiveUtils.responsiveSpacing(
                                        context, 34.0)), // AppSpacing.chartBaseline

                                // Main content area
                                Expanded(
                                  child: ComingSoonContentWidget(trainingType: widget.trainingType),
                                ),
                              ],
                            ),
                    ),
                  ),
                  // Loading overlay when training is starting
                  if (trainingState.isStarting)
                    Container(
                      width: double.infinity,
                      height: double.infinity,
                      color: Colors.black.withValues(alpha: 0.7),
                      child: const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              color: Colors.white,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Initializing training...',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  // Unified bottom bar with back and skip buttons
                  if (widget.trainingType == 'endurance' && _hasReachedThreshold)
                    Consumer(
                      builder: (context, ref, child) {
                        final trainingState = ref.watch(trainingModeControllerProvider);
                        return UnifiedBottomBar.backAndSkip(
                          onBack: _isForceHigh() ? null : _handleBackNavigation,
                          onSkip: trainingState.isSkipInProgress || _isSkipButtonDisabled() ? null : () {
                            ref.read(trainingModeControllerProvider.notifier).skipEnduranceRep();
                          },
                        );
                      },
                    )
                  else
                    UnifiedBottomBar.backOnly(
                      onPressed: _isForceHigh() ? null : _handleBackNavigation,
                      iconColor: TrainingSessionUtils.getBackButtonIconColor(context, widget.trainingType),
                    ),
                ],
              ),
            );
          }
        ),
      ),
    );
  }

  Widget _buildPlaygroundContent() {
    // Use mobile alignment utility for consistent calculation
    final backButtonVisualCenter =
        MobileAlignmentUtils.calculateBackButtonVisualCenter(context);

    // Account for full line thickness (3.0px barWidth) to align visual baseline
    const lineThickness = 3.0; // AppSpacing.lineThickness
    final adjustedPadding = backButtonVisualCenter + lineThickness;

    return Stack(
      children: [
        // Chart takes full available space
        Padding(
          padding: EdgeInsets.only(bottom: adjustedPadding),
          child: CentralizedRealTimeForceChart(
            onTap: _handleTareCalibration,
          ),
        ),
        // Title overlay
        const TrainingTitleOverlayWidget(
          title: 'Playground', // AppStrings.playgroundOverlay
          icon: Icons.accessibility_new,
        ),
      ],
    );
  }

  Widget _buildMaxPullContent() {
    // Use mobile alignment utility for consistent calculation
    final backButtonVisualCenter =
        MobileAlignmentUtils.calculateBackButtonVisualCenter(context);

    // Account for full line thickness (3.0px barWidth) to align visual baseline
    const lineThickness = 3.0; // AppSpacing.lineThickness
    final adjustedPadding = backButtonVisualCenter + lineThickness;

    return Stack(
      children: [
        // Chart takes full available space (same as playground mode)
        Padding(
          padding: EdgeInsets.only(bottom: adjustedPadding),
          child: CentralizedRealTimeForceChart(
            onTap: _handleTareCalibration,
          ),
        ),
        // Title overlay
        const TrainingTitleOverlayWidget(
          title: 'Max Pull', // AppStrings.maxPull
          icon: Icons.timeline,
        ),
        // Hand indicators (L-R containers and polygons)
        MaxPullHandIndicatorsWidget(hasReachedThreshold: _hasReachedThreshold),
        // Max and effort value displays
        MaxPullValueDisplayWidget(hasReachedThreshold: _hasReachedThreshold),
      ],
    );
  }

  Widget _buildSustainableForceContent() {
    // Use mobile alignment utility for consistent calculation
    final backButtonVisualCenter =
        MobileAlignmentUtils.calculateBackButtonVisualCenter(context);

    // Account for full line thickness (3.0px barWidth) to align visual baseline
    const lineThickness = 3.0; // AppSpacing.lineThickness
    final adjustedPadding = backButtonVisualCenter + lineThickness;

    return Stack(
      children: [
        // Chart takes full available space (same as max pull mode)
        Padding(
          padding: EdgeInsets.only(bottom: adjustedPadding),
          child: CentralizedRealTimeForceChart(
            onTap: _handleTareCalibration,
          ),
        ),
        // Title overlay
        const TrainingTitleOverlayWidget(
          title: 'Sustainable Force', // AppStrings.sustainableForceOverlay
          icon: Icons.trending_up,
        ),
        // Hand indicators (L-R containers and polygons) - sustainable force specific
        SustainableForceHandIndicatorsWidget(hasReachedThreshold: _hasReachedThreshold),
        // Max and effort value displays - reuse max pull displays for now
        MaxPullValueDisplayWidget(hasReachedThreshold: _hasReachedThreshold),
      ],
    );
  }

  Widget _buildEnduranceContent() {
    // Use mobile alignment utility for consistent calculation
    final backButtonVisualCenter =
        MobileAlignmentUtils.calculateBackButtonVisualCenter(context);

    // Account for full line thickness (3.0px barWidth) to align visual baseline
    const lineThickness = 3.0; // AppSpacing.lineThickness
    final adjustedPadding = backButtonVisualCenter + lineThickness;

    return Stack(
      children: [
        // Chart takes full available space (freeze BLE data during RH/LH IN X periods)
        Padding(
          padding: EdgeInsets.only(bottom: adjustedPadding),
          child: CentralizedRealTimeForceChart(
            showTrainingDisplay: false, // Disable chart's PULL display for endurance
            freezeBleData: _shouldHideChartDuringRest(), // Freeze BLE data during rest periods
          ),
        ),
        // Title overlay
        const TrainingTitleOverlayWidget(
          title: 'Endurance', // AppStrings.endurance
          icon: Icons.timer,
        ),
        // Custom training display with PULL RH/LH message and kg values
        Consumer(
          builder: (context, ref, child) {
            final trainingState = ref.watch(trainingModeControllerProvider);
            final currentValue = trainingState.currentSession?.currentValue;
            
            return EnduranceTrainingDisplayWidget(
              currentValue: currentValue,
              hasReachedThreshold: _hasReachedThreshold,
            );
          },
        ),
        // Show endurance hand indicators after threshold
        if (_hasReachedThreshold) ...[
          EnduranceHandIndicatorsWidget(hasReachedThreshold: _hasReachedThreshold),
          EnduranceEffortDisplayWidget(hasReachedThreshold: _hasReachedThreshold),
        ],
      ],
    );
  }

  Widget _buildInitializingContent() {
    // Use mobile alignment utility for consistent calculation
    final backButtonVisualCenter =
        MobileAlignmentUtils.calculateBackButtonVisualCenter(context);

    // Account for full line thickness (3.0px barWidth) to align visual baseline
    const lineThickness = 3.0; // AppSpacing.lineThickness
    final adjustedPadding = backButtonVisualCenter + lineThickness;

    return Stack(
      children: [
        // Chart takes full available space but shows loading state
        Padding(
          padding: EdgeInsets.only(bottom: adjustedPadding),
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16.0), // AppBorderRadius.lg
              border: Border.all(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                width: 1.0,
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: Theme.of(context).colorScheme.primary,
                    strokeWidth: 3,
                  ),
                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 16.0)), // AppSpacing.md
                  Text(
                    'Initializing training...',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 16.0 * ResponsiveUtils.responsiveFontScale(context), // AppFontSizes.md
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Title overlay
        TrainingTitleOverlayWidget(
          title: widget.trainingType == 'playground'
              ? 'Playground'
              : widget.trainingType == 'max_pull'
                  ? 'Max Pull'
                  : 'Sustainable Force', // AppStrings constants
          icon: widget.trainingType == 'playground'
              ? Icons.accessibility_new
              : widget.trainingType == 'max_pull'
                  ? Icons.timeline
                  : Icons.trending_up,
        ),
      ],
    );
  }

}