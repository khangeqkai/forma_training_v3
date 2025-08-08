import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/providers/app_lifecycle_provider.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import '../../../climbing_metrics/presentation/controllers/climbing_metrics_controller.dart';
import '../../domain/entities/session_rating_entity.dart';
import '../widgets/modals/session_rating_modal.dart';
import '../widgets/modals/device_picker_modal.dart';
import '../widgets/sleep_countdown_back_button.dart';
import '../widgets/max_pull_save_form_fields.dart';
import '../../../profile/domain/entities/climbing_grade_entity.dart';
import '../../domain/services/climbing_grade_session_service.dart';

class MaxPullSessionSavePage extends ConsumerStatefulWidget {
  const MaxPullSessionSavePage({super.key});

  @override
  ConsumerState<MaxPullSessionSavePage> createState() => _MaxPullSessionSavePageState();
}

class _MaxPullSessionSavePageState extends ConsumerState<MaxPullSessionSavePage> {
  SessionRating? _selectedRating;
  TrainingDeviceEntity? _selectedDevice;
  bool _isModalOpen = false;
  late TextEditingController _notesController;
  late FocusNode _notesFocusNode;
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
      // Don't auto-select - let user see hint text and choose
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
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;

    return Scaffold(
      backgroundColor: Colors.transparent,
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
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent)),
                    // Title positioned like other pages (inside SafeArea)
                    _buildSavePageTitle(context),
                    SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),
                    // All form fields grouped at the top
                    Consumer(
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
                    const Spacer(), // Push bottom action bar down
                  ],
                ),
              ),
            ),
            // Bottom navigation bar positioned outside SafeArea (like main navigation)
            Positioned(
              left: 0,
              right: 0,
              bottom: bottomPadding + AppSpacing.sm,
              child: _buildBottomActionBar(context, isSmallScreen),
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
          'Max Pull Save',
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


  Widget _buildBottomActionBar(BuildContext context, bool isSmallScreen) {
    final containerHeight = isSmallScreen ? 72.0 : 80.0;
    final sideSpacing = isSmallScreen ? 8.0 : 16.0;
    final buttonHeight = isSmallScreen ? AppSpacing.navButtonHeightSmall : AppSpacing.navButtonHeightStandard;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: containerHeight,
      margin: EdgeInsets.only(left: sideSpacing, right: sideSpacing),
      child: Stack(
        children: [
          // Left button - Back (with sleep countdown)
          Positioned(
            left: 0,
            top: (containerHeight - buttonHeight) / 2,
            width: buttonHeight,
            height: buttonHeight,
            child: SleepCountdownBackButton(
              onPressed: () => _handleBackNavigation(context),
              backgroundColor: colorScheme.surface,
              iconColor: colorScheme.onSurface,
            ),
          ),
          // Center section - Save button (long like nav center)
          Positioned(
            left: buttonHeight + 16,
            right: buttonHeight + 16,
            top: (containerHeight - buttonHeight) / 2,
            height: buttonHeight,
            child: Container(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(AppBorderRadius.button),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.shadow.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppBorderRadius.button),
                  onTap: () => _handleSave(context),
                  child: Center(
                    child: Text(
                      'Save',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: ResponsiveUtils.responsiveFontScale(context) * (isSmallScreen ? 14 : 16),
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Right button - No (circular like nav)
          Positioned(
            right: 0,
            top: (containerHeight - buttonHeight) / 2,
            width: buttonHeight,
            height: buttonHeight,
            child: Container(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.shadow.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => _handleNo(context),
                  child: Icon(
                    Icons.close,
                    color: colorScheme.onSurface,
                    size: isSmallScreen ? 20.0 : 24.0,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleBackNavigation(BuildContext context) {
    // Return to Max Pull training page without stopping the session
    Navigator.of(context).pop();
  }

  Future<void> _handleSave(BuildContext context) async {
    // Show rating dialog first if no rating selected
    if (_selectedRating == null) {
      _showSessionRatingPicker(context);
      // Return early to let user select rating, they can press Save again
      return;
    }
    
    // TODO: Save the session with rating, device, notes, weight, and climbing grade data
    // Rating: _selectedRating
    // Device: _selectedDevice
    // Notes: _notesController.text
    // Weight: _currentWeight
    // Bouldering Grade: _currentBoulderingGrade (_currentBoulderingScale)
    // Sport Climbing Grade: _currentSportClimbingGrade (_currentSportClimbingScale)
    // For now, just proceed with the original flow
    if (!context.mounted) return;
    await _stopTrainingMode(context);
    if (context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  Future<void> _handleNo(BuildContext context) async {
    // Stop training mode and exit the flow
    await _stopTrainingMode(context);
    if (context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  void _showSessionRatingPicker(BuildContext context) async {
    if (_isModalOpen) return;
    _isModalOpen = true;

    // Dismiss keyboard
    _notesFocusNode.unfocus();
    FocusScope.of(context).unfocus();

    await Future.delayed(const Duration(milliseconds: 200));

    if (!mounted) {
      _isModalOpen = false;
      return;
    }

    // Set default if no value exists
    if (_selectedRating == null) {
      setState(() {
        _selectedRating = const SessionRating.feltGreat();
      });
    }

    if (!mounted) {
      _isModalOpen = false;
      return;
    }

    if (!context.mounted) {
      _isModalOpen = false;
      return;
    }

    await showCupertinoModalPopup(
      context: context,
      builder: (modalContext) => SessionRatingModal(
        initialRating: _selectedRating,
        onRatingChanged: (rating) {
          setState(() {
            _selectedRating = rating;
          });
        },
      ),
    );

    _isModalOpen = false;
    if (context.mounted) {
      FocusScope.of(context).unfocus();
      _notesFocusNode.unfocus();
    }
  }

  void _showDevicePicker(BuildContext context) async {
    if (_isModalOpen) return;
    _isModalOpen = true;

    // Dismiss keyboard
    _notesFocusNode.unfocus();
    FocusScope.of(context).unfocus();

    await Future.delayed(const Duration(milliseconds: 200));

    if (!mounted) {
      _isModalOpen = false;
      return;
    }

    // Ensure devices are loaded first
    final user = ref.read(currentUserProvider);
    if (user == null) {
      _isModalOpen = false;
      return;
    }

    // Show modal immediately with loading state while fetching devices
    if (!context.mounted) {
      _isModalOpen = false;
      return;
    }

    // Show modal with current state (might be loading)
    showCupertinoModalPopup(
      context: context,
      builder: (modalContext) => Consumer(
        builder: (context, ref, child) {
          final deviceState = ref.watch(trainingDeviceControllerProvider);
          
          // Trigger device loading if needed
          if (deviceState.devices.isEmpty && !deviceState.isLoading && deviceState.error == null) {
            // Schedule device loading after the modal is shown
            Future.microtask(() {
              ref.read(trainingDeviceControllerProvider.notifier).getUserDevices(user.id);
            });
          }
          
          return DevicePickerModal(
            initialDevice: _selectedDevice,
            devices: deviceState.devices,
            isLoading: deviceState.isLoading,
            onDeviceChanged: (device) {
              setState(() {
                _selectedDevice = device;
              });
            },
          );
        },
      ),
    ).then((_) {
      _isModalOpen = false;
      if (context.mounted) {
        FocusScope.of(context).unfocus();
        _notesFocusNode.unfocus();
      }
    });
  }

  void _adjustWeight(int delta) async {
    // If no current weight, start with a default weight (70kg)
    final baseWeight = _currentWeight ?? 70.0;
    final newWeight = (baseWeight + delta).clamp(30.0, 200.0); // Reasonable weight limits
    
    setState(() {
      _currentWeight = newWeight;
    });
    
    // Update climbing metrics in database if they exist
    final user = ref.read(currentUserProvider);
    final metricsState = ref.read(climbingMetricsControllerProvider);
    
    if (user != null && metricsState.metrics != null) {
      try {
        await ref.read(climbingMetricsControllerProvider.notifier).updateClimbingMetrics(
          currentMetrics: metricsState.metrics!,
          weight: newWeight,
          isWeightMetric: true,
        );
      } catch (e) {
        // Handle error silently in production
      }
    }
  }

  Future<void> _loadClimbingGradeData() async {
    final service = ref.read(climbingGradeSessionServiceProvider);
    final result = await service.loadClimbingGradeData();
    setState(() {
      _gradeData = result;
    });
  }

  void _adjustBoulderingGrade(int delta) {
    if (_currentBoulderingScale == null || _currentBoulderingGrade == null) return;

    final service = ref.read(climbingGradeSessionServiceProvider);
    final newGrade = service.adjustBoulderingGrade(
      gradeData: _gradeData,
      currentScale: _currentBoulderingScale!,
      currentGrade: _currentBoulderingGrade!,
      delta: delta,
    );

    if (newGrade != null) {
      setState(() {
        _currentBoulderingGrade = newGrade;
      });

      service.updateClimbingGradeInDatabase(
        boulderingGrade: newGrade,
        sportClimbingGrade: null,
        currentBoulderingGrade: _currentBoulderingGrade,
        currentSportClimbingGrade: _currentSportClimbingGrade,
      );
    }
  }

  void _adjustSportClimbingGrade(int delta) {
    if (_currentSportClimbingScale == null || _currentSportClimbingGrade == null) return;

    final service = ref.read(climbingGradeSessionServiceProvider);
    final newGrade = service.adjustSportClimbingGrade(
      gradeData: _gradeData,
      currentScale: _currentSportClimbingScale!,
      currentGrade: _currentSportClimbingGrade!,
      delta: delta,
    );

    if (newGrade != null) {
      setState(() {
        _currentSportClimbingGrade = newGrade;
      });

      service.updateClimbingGradeInDatabase(
        boulderingGrade: null,
        sportClimbingGrade: newGrade,
        currentBoulderingGrade: _currentBoulderingGrade,
        currentSportClimbingGrade: _currentSportClimbingGrade,
      );
    }
  }

  
  void _ensureDefaultGrades() {
    final service = ref.read(climbingGradeSessionServiceProvider);
    final defaults = service.getDefaultGrades(_gradeData);
    
    if (_currentBoulderingScale == null && defaults.boulderingScale != null) {
      setState(() {
        _currentBoulderingScale = defaults.boulderingScale;
        _currentBoulderingGrade = defaults.boulderingGrade;
      });
    }
    
    if (_currentSportClimbingScale == null && defaults.sportClimbingScale != null) {
      setState(() {
        _currentSportClimbingScale = defaults.sportClimbingScale;
        _currentSportClimbingGrade = defaults.sportClimbingGrade;
      });
    }
  }

  Future<void> _stopTrainingMode(BuildContext context) async {
    if (!context.mounted) return;
    
    try {
      // Reset lifecycle flag since this is manual stop
      final lifecycleManager = ref.read(appLifecycleManagerProvider);
      lifecycleManager.resetLifecyclePauseFlag();
      
      // Stop the training mode
      final trainingController = ref.read(trainingModeControllerProvider.notifier);
      await trainingController.stopTrainingMode(force: true);
    } catch (e) {
      // Handle error silently - widget might be disposed
    }
  }
}