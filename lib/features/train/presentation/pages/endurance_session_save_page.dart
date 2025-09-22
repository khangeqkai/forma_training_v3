import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import '../../../climbing_metrics/presentation/controllers/climbing_metrics_controller.dart';
import '../../domain/entities/session_rating_entity.dart';
import '../widgets/max_pull_save_form_fields.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../profile/domain/entities/climbing_grade_entity.dart';
import '../../domain/services/climbing_grade_session_service.dart';
import '../services/max_pull_save_modal_handler.dart';
import '../services/max_pull_metrics_adjustment_service.dart';
import '../providers/endurance_session_providers.dart';
import '../providers/realtime_rep_breakdown_providers.dart';

class EnduranceSessionSavePage extends ConsumerStatefulWidget {
  final bool returnToTrainings;
  final String? preferredDeviceId;
  
  const EnduranceSessionSavePage({
    super.key,
    this.returnToTrainings = false,
    this.preferredDeviceId,
  });

  @override
  ConsumerState<EnduranceSessionSavePage> createState() => _EnduranceSessionSavePageState();
}

class _EnduranceSessionSavePageState extends ConsumerState<EnduranceSessionSavePage> {
  SessionRating? _selectedRating;
  TrainingDeviceEntity? _selectedDevice;
  late TextEditingController _notesController;
  late FocusNode _notesFocusNode;
  late MaxPullSaveModalHandler _modalHandler;
  late MaxPullMetricsAdjustmentService _metricsService;
  double? _currentWeight;
  
  // Climbing grade state
  String? _currentBoulderingScale;
  String? _currentBoulderingGrade;
  String? _currentSportClimbingScale;
  String? _currentSportClimbingGrade;
  Map<ClimbingType, Map<String, List<String>>> _gradeData = {};

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController();
    _notesFocusNode = FocusNode();
    _modalHandler = MaxPullSaveModalHandler();
    _metricsService = MaxPullMetricsAdjustmentService(ref);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserDevices();
      _loadUserClimbingMetrics();
      _loadClimbingGradeData();
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    _notesFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadUserDevices() async {
    final user = ref.read(currentUserProvider);
    if (user != null) {
      await ref.read(trainingDeviceControllerProvider.notifier).getUserDevices(user.id);
      
      // Wait for devices to load
      await Future.delayed(const Duration(milliseconds: 100));
      final deviceState = ref.read(trainingDeviceControllerProvider);
      
      if (deviceState.devices.isNotEmpty && _selectedDevice == null) {
        TrainingDeviceEntity? targetDevice;
        
        // First priority: Use preferredDeviceId if provided (from endurance profile)
        if (widget.preferredDeviceId != null) {
          targetDevice = deviceState.devices.firstWhere(
            (device) => device.id == widget.preferredDeviceId,
            orElse: () => deviceState.devices.first,
          );
        } else {
          // Fallback: Auto-select "Due True Edge" if available
          targetDevice = deviceState.devices.firstWhere(
            (device) => device.nickname.toLowerCase().contains('due') && 
                        device.nickname.toLowerCase().contains('20mm') &&
                        device.nickname.toLowerCase().contains('true edge'),
            orElse: () => deviceState.devices.firstWhere(
              (device) => device.sizeMm == 20 && 
                          device.nickname.toLowerCase().contains('due'),
              orElse: () => deviceState.devices.firstWhere(
                (device) => device.sizeMm == 20,
                orElse: () => deviceState.devices.first, // Fallback to first device
              ),
            ),
          );
        }
        
        setState(() {
          _selectedDevice = targetDevice;
        });
      }
    }
  }

  Future<void> _loadUserClimbingMetrics() async {
    final user = ref.read(currentUserProvider);
    if (user != null) {
      try {
        await ref.read(climbingMetricsControllerProvider.notifier).getClimbingMetrics(user.id);
        
        // Wait a moment for state to update, then read again
        await Future.delayed(const Duration(milliseconds: 100));
        final metricsState = ref.read(climbingMetricsControllerProvider);
        
        if (metricsState.metrics != null) {
          final metrics = metricsState.metrics!;
          setState(() {
            _currentWeight = metrics.weightKg;
            _currentBoulderingScale = metrics.boulderingScale;
            _currentBoulderingGrade = metrics.boulderingGrade;
            _currentSportClimbingScale = metrics.sportClimbingScale;
            _currentSportClimbingGrade = metrics.sportClimbingGrade;
          });
        } else {
          // Set a default weight if no metrics exist
          setState(() {
            _currentWeight = 70.0; // Default 70kg
          });
        }
      } catch (e) {
        // Set a default weight on error
        setState(() {
          _currentWeight = 70.0; // Default 70kg
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: false, // Prevent automatic resizing
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context)
                  .colorScheme
                  .primaryContainer, // Auth gradient start
              Theme.of(context).colorScheme.secondary, // Auth gradient end
            ],
          ),
        ),
        child: Stack(
          children: [
            // Main content with SafeArea containing the title (like other pages)
            SafeArea(
              child: Column(
                children: [
                  // Fixed title at top
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent)),
                        _buildSavePageTitle(context),
                        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),
                      ],
                    ),
                  ),
                  // Scrollable form content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(
                        bottom: AppSpacing.floatingNavSpacing, // Space for bottom action bar
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
                        ),
                        child: Consumer(
                          builder: (context, ref, child) {
                            final metricsState = ref.watch(climbingMetricsControllerProvider);
                            
                            // Update local state when metrics become available
                            if (metricsState.metrics != null && 
                                (_currentBoulderingScale == null || _currentSportClimbingScale == null)) {
                              final metrics = metricsState.metrics!;
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                setState(() {
                                  _currentWeight = metrics.weightKg;
                                  _currentBoulderingScale = metrics.boulderingScale;
                                  _currentBoulderingGrade = metrics.boulderingGrade;
                                  _currentSportClimbingScale = metrics.sportClimbingScale;
                                  _currentSportClimbingGrade = metrics.sportClimbingGrade;
                                });
                              });
                            }
                            
                            return MaxPullSaveFormFields(
                              selectedRating: _selectedRating,
                              selectedDevice: _selectedDevice,
                              notesController: _notesController,
                              notesFocusNode: _notesFocusNode,
                              currentWeight: _currentWeight,
                              currentBoulderingScale: _currentBoulderingScale,
                              currentBoulderingGrade: _currentBoulderingGrade,
                              currentSportClimbingScale: _currentSportClimbingScale,
                              currentSportClimbingGrade: _currentSportClimbingGrade,
                              gradeData: _gradeData,
                              onRatingTap: () => _showSessionRatingPicker(context),
                              onDeviceTap: () => _showDevicePicker(context),
                              onNotesChanged: () => setState(() {}),
                              onWeightDecrease: () => _adjustWeight(-1),
                              onWeightIncrease: () => _adjustWeight(1),
                              onBoulderingDecrease: () => _adjustBoulderingGrade(-1),
                              onBoulderingIncrease: () => _adjustBoulderingGrade(1),
                              onSportClimbingDecrease: () => _adjustSportClimbingGrade(-1),
                              onSportClimbingIncrease: () => _adjustSportClimbingGrade(1),
                              onEnsureDefaultGrades: _ensureDefaultGrades,
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Bottom navigation bar positioned outside SafeArea (like main navigation)
            UnifiedBottomBar.saveOrDiscard(
              onSave: () => _handleSave(context),
              onDiscard: () => _handleNo(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSavePageTitle(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          Icons.save_outlined,
          color: Theme.of(context).colorScheme.onInverseSurface,
          size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.titleOverlay),
        ),
        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.smMd)),
        Text(
          'Endurance Save',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: Theme.of(context).colorScheme.onInverseSurface,
            fontWeight: FontWeight.bold,
            fontSize: (ResponsiveUtils.isSmallMobile(context) 
                ? AppFontSizes.titleOverlaySmall 
                : AppFontSizes.titleOverlayStandard) *
                ResponsiveUtils.responsiveFontScale(context),
            height: AppLineHeights.normal,
          ),
        ),
      ],
    );
  }



  Future<void> _handleSave(BuildContext context) async {
    debugPrint('🔄 [EnduranceSave] Save button pressed');
    
    // Show rating dialog first if no rating selected
    if (_selectedRating == null) {
      debugPrint('⚠️ [EnduranceSave] No rating selected, showing picker');
      _showSessionRatingPicker(context);
      // Return early to let user select rating, they can press Save again
      return;
    }
    
    final user = ref.read(currentUserProvider);
    if (user == null) {
      debugPrint('❌ [EnduranceSave] No user found');
      return;
    }

    debugPrint('✅ [EnduranceSave] User found: ${user.id}');
    debugPrint('🔍 [EnduranceSave] Selected rating: ${_selectedRating?.value} (${_selectedRating?.displayName})');
    debugPrint('🔍 [EnduranceSave] Notes text: "${_notesController.text}"');

    // Save climbing metrics if they exist and user has made changes
    final metricsState = ref.read(climbingMetricsControllerProvider);
    if (metricsState.metrics != null && 
        (_metricsService.hasMetricsChanged(
          currentMetrics: metricsState.metrics!,
          weight: _currentWeight,
          boulderingScale: _currentBoulderingScale,
          boulderingGrade: _currentBoulderingGrade,
          sportClimbingScale: _currentSportClimbingScale,
          sportClimbingGrade: _currentSportClimbingGrade,
        ))) {
      try {
        debugPrint('🔄 [EnduranceSave] Updating climbing metrics');
        await ref.read(climbingMetricsControllerProvider.notifier).updateClimbingMetrics(
          currentMetrics: metricsState.metrics!,
          weight: _currentWeight,
          boulderingScale: _currentBoulderingScale,
          boulderingGrade: _currentBoulderingGrade,
          sportClimbingScale: _currentSportClimbingScale,
          sportClimbingGrade: _currentSportClimbingGrade,
        );
        debugPrint('✅ [EnduranceSave] Climbing metrics updated');
      } catch (e) {
        debugPrint('❌ [EnduranceSave] Error updating climbing metrics: $e');
      }
    }
    
    // Extract session data from training mode controller
    final trainingState = ref.read(trainingModeControllerProvider);
    final currentSession = trainingState.unsavedSession ?? trainingState.currentSession;
    
    debugPrint('🔄 [EnduranceSave] Current session: ${currentSession?.sessionId}');
    
    if (currentSession != null) {
      try {
        debugPrint('🔄 [EnduranceSave] Starting endurance session save...');
        
        // Get the save service and save session (rep breakdowns already saved in real-time)
        final saveService = ref.read(enhancedEnduranceSessionSaveServiceProvider);
        final result = await saveService.saveEnduranceSession(
          trainingSession: currentSession,
          ref: ref,
          sessionRating: _selectedRating!.value,
          notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        );
        
        result.fold(
          (failure) {
            debugPrint('❌ [EnduranceSave] Save failed: ${failure.message}');
            // Show error but don't prevent navigation
            if (context.mounted) {
              SnackBarService.showWarning(
                context,
                'Warning: ${failure.message}',
              );
            }
          },
          (savedSession) {
            // Successfully saved
            debugPrint('✅ [EnduranceSave] Session saved successfully: ${savedSession.id}');
          },
        );
      } catch (e) {
        debugPrint('❌ [EnduranceSave] Exception during save: $e');
        // Show error but don't prevent navigation - this is not critical for user flow
        if (context.mounted) {
          SnackBarService.showWarning(
            context,
            'Warning: Failed to save session data: $e',
          );
        }
      }
    } else {
      debugPrint('⚠️ [EnduranceSave] No current session found');
    }
    
    if (!context.mounted) return;
    
    debugPrint('🔄 [EnduranceSave] Stopping training mode');
    
    try {
      // Stop training mode - no lifecycle reset needed in simplified approach
      
      final trainingController = ref.read(trainingModeControllerProvider.notifier);
      await trainingController.stopTrainingMode(force: true);
      
      debugPrint('✅ [EnduranceSave] Training mode stopped successfully');
    } catch (e) {
      debugPrint('❌ [EnduranceSave] Error stopping training mode: $e');
    }
    
    if (context.mounted) {
      debugPrint('🔄 [EnduranceSave] Navigating back...');
      
      // Simple navigation - just pop back to the previous screen
      Navigator.of(context).pop();
      
      debugPrint('✅ [EnduranceSave] Navigation completed');
    }
  }

  Future<void> _handleNo(BuildContext context) async {
    debugPrint('🔄 [EnduranceSave] No button pressed - discarding session');
    
    // Clean up real-time rep breakdown data for discarded session
    try {
      final trainingState = ref.read(trainingModeControllerProvider);
      final currentSession = trainingState.unsavedSession ?? trainingState.currentSession;
      
      if (currentSession?.sessionId != null) {
        debugPrint('🧹 [EnduranceSave] Cleaning up real-time rep breakdown data for discarded session');
        final realTimeService = ref.read(realTimeRepBreakdownServiceProvider);
        await realTimeService.cleanupSessionBreakdowns(currentSession!.sessionId);
        debugPrint('✅ [EnduranceSave] Real-time rep breakdown cleanup completed');
      }
    } catch (e) {
      debugPrint('❌ [EnduranceSave] Error cleaning up real-time rep breakdown data: $e');
      // Don't block the discard flow for cleanup errors
    }
    
    // Stop training mode
    try {
      // No lifecycle reset needed in simplified approach
      
      final trainingController = ref.read(trainingModeControllerProvider.notifier);
      await trainingController.stopTrainingMode(force: true);
      
      debugPrint('✅ [EnduranceSave] Training mode stopped for discard');
    } catch (e) {
      debugPrint('❌ [EnduranceSave] Error stopping training mode: $e');
    }
    
    if (context.mounted) {
      debugPrint('🔄 [EnduranceSave] Navigating back after discard');
      
      // Simple navigation - just pop back to the previous screen
      Navigator.of(context).pop();
      
      debugPrint('✅ [EnduranceSave] Discard navigation completed');
    }
  }

  void _showSessionRatingPicker(BuildContext context) async {
    await _modalHandler.showSessionRatingPicker(
      context: context,
      notesFocusNode: _notesFocusNode,
      currentRating: _selectedRating,
      onRatingChanged: (rating) {
        setState(() {
          _selectedRating = rating;
        });
      },
    );
  }

  void _showDevicePicker(BuildContext context) async {
    await _modalHandler.showDevicePicker(
      context: context,
      ref: ref,
      notesFocusNode: _notesFocusNode,
      currentDevice: _selectedDevice,
      onDeviceChanged: (device) {
        setState(() {
          _selectedDevice = device;
        });
      },
    );
  }

  void _adjustWeight(int delta) async {
    final newWeight = await _metricsService.adjustWeight(
      currentWeight: _currentWeight,
      delta: delta,
    );
    setState(() {
      _currentWeight = newWeight;
    });
  }

  Future<void> _loadClimbingGradeData() async {
    debugPrint('📊 [EnduranceSave] Loading climbing grade data...');
    final service = ref.read(climbingGradeSessionServiceProvider);
    final result = await service.loadClimbingGradeData();
    debugPrint('📊 [EnduranceSave] Loaded grade data with keys: ${result.keys.toList()}');
    
    setState(() {
      _gradeData = result;
    });
    
    debugPrint('📊 [EnduranceSave] Grade data set in state: ${_gradeData.keys.toList()}');
  }

  void _adjustBoulderingGrade(int delta) {
    debugPrint('🔧 [EnduranceSave] Adjusting bouldering grade by $delta');
    debugPrint('  - Current scale: $_currentBoulderingScale');
    debugPrint('  - Current grade: $_currentBoulderingGrade');
    debugPrint('  - Grade data keys: ${_gradeData.keys.toList()}');
    
    final newGrade = _metricsService.adjustBoulderingGrade(
      gradeData: _gradeData,
      currentScale: _currentBoulderingScale,
      currentGrade: _currentBoulderingGrade,
      delta: delta,
    );
    
    debugPrint('  - New grade: $newGrade');
    
    if (newGrade != null) {
      setState(() {
        _currentBoulderingGrade = newGrade;
      });
      debugPrint('  - Updated to: $_currentBoulderingGrade');
    } else {
      debugPrint('  - ❌ Grade adjustment returned null');
    }
  }

  void _adjustSportClimbingGrade(int delta) {
    debugPrint('🔧 [EnduranceSave] Adjusting sport climbing grade by $delta');
    debugPrint('  - Current scale: $_currentSportClimbingScale');
    debugPrint('  - Current grade: $_currentSportClimbingGrade');
    debugPrint('  - Grade data keys: ${_gradeData.keys.toList()}');
    
    final newGrade = _metricsService.adjustSportClimbingGrade(
      gradeData: _gradeData,
      currentScale: _currentSportClimbingScale,
      currentGrade: _currentSportClimbingGrade,
      delta: delta,
    );
    
    debugPrint('  - New grade: $newGrade');
    
    if (newGrade != null) {
      setState(() {
        _currentSportClimbingGrade = newGrade;
      });
      debugPrint('  - Updated to: $_currentSportClimbingGrade');
    } else {
      debugPrint('  - ❌ Grade adjustment returned null');
    }
  }

  
  void _ensureDefaultGrades() {
    final defaults = _metricsService.ensureDefaultGrades(
      gradeData: _gradeData,
      currentBoulderingScale: _currentBoulderingScale,
      currentBoulderingGrade: _currentBoulderingGrade,
      currentSportClimbingScale: _currentSportClimbingScale,
      currentSportClimbingGrade: _currentSportClimbingGrade,
    );
    
    setState(() {
      _currentBoulderingScale = defaults.boulderingScale;
      _currentBoulderingGrade = defaults.boulderingGrade;
      _currentSportClimbingScale = defaults.sportClimbingScale;
      _currentSportClimbingGrade = defaults.sportClimbingGrade;
    });
  }

}