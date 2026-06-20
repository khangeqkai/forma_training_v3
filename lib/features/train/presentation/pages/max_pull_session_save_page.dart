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
import '../controllers/max_pull_session_controller.dart';

class MaxPullSessionSavePage extends ConsumerStatefulWidget {
  final bool returnToTrainings;
  final String? preferredDeviceId;

  const MaxPullSessionSavePage({
    super.key,
    this.returnToTrainings = false,
    this.preferredDeviceId,
  });

  @override
  ConsumerState<MaxPullSessionSavePage> createState() =>
      _MaxPullSessionSavePageState();
}

class _MaxPullSessionSavePageState
    extends ConsumerState<MaxPullSessionSavePage> {
  SessionRating? _selectedRating;
  TrainingDeviceEntity? _selectedDevice;
  late TextEditingController _notesController;
  late FocusNode _notesFocusNode;
  late MaxPullSaveModalHandler _modalHandler;
  late MaxPullMetricsAdjustmentService _metricsService;
  double? _currentWeight;

  // In-flight guard: prevents a double-tap from launching a second concurrent
  // save (which would write a duplicate session).
  bool _isSaving = false;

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
      await ref
          .read(trainingDeviceControllerProvider.notifier)
          .getUserDevices(user.id);

      // Wait for devices to load
      await Future.delayed(const Duration(milliseconds: 100));
      final deviceState = ref.read(trainingDeviceControllerProvider);

      if (deviceState.devices.isNotEmpty && _selectedDevice == null) {
        TrainingDeviceEntity? targetDevice;

        // First priority: Use preferredDeviceId if provided (from structured training profile)
        if (widget.preferredDeviceId != null) {
          targetDevice = deviceState.devices.firstWhere(
            (device) => device.id == widget.preferredDeviceId,
            orElse: () => deviceState.devices.first,
          );
        } else {
          // Fallback: Auto-select "Due True Edge" if available
          targetDevice = deviceState.devices.firstWhere(
            (device) =>
                device.nickname.toLowerCase().contains('due') &&
                device.nickname.toLowerCase().contains('20mm') &&
                device.nickname.toLowerCase().contains('true edge'),
            orElse: () => deviceState.devices.firstWhere(
              (device) =>
                  device.sizeMm == 20 &&
                  device.nickname.toLowerCase().contains('due'),
              orElse: () => deviceState.devices.firstWhere(
                (device) => device.sizeMm == 20,
                orElse: () =>
                    deviceState.devices.first, // Fallback to first device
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
        await ref
            .read(climbingMetricsControllerProvider.notifier)
            .getClimbingMetrics(user.id);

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
                      horizontal: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.pageContent),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                            height: ResponsiveUtils.responsiveSpacing(
                                context, AppSpacing.pageContent)),
                        _buildSavePageTitle(context),
                        SizedBox(
                            height: ResponsiveUtils.responsiveSpacing(
                                context, AppSpacing.xl)),
                      ],
                    ),
                  ),
                  // Scrollable form content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(
                        bottom: AppSpacing
                            .floatingNavSpacing, // Space for bottom action bar
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.pageContent),
                        ),
                        child: Consumer(
                          builder: (context, ref, child) {
                            final metricsState =
                                ref.watch(climbingMetricsControllerProvider);

                            // Update local state when metrics become available
                            if (metricsState.metrics != null &&
                                (_currentBoulderingScale == null ||
                                    _currentSportClimbingScale == null)) {
                              final metrics = metricsState.metrics!;
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                setState(() {
                                  _currentWeight = metrics.weightKg;
                                  _currentBoulderingScale =
                                      metrics.boulderingScale;
                                  _currentBoulderingGrade =
                                      metrics.boulderingGrade;
                                  _currentSportClimbingScale =
                                      metrics.sportClimbingScale;
                                  _currentSportClimbingGrade =
                                      metrics.sportClimbingGrade;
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
                              currentSportClimbingScale:
                                  _currentSportClimbingScale,
                              currentSportClimbingGrade:
                                  _currentSportClimbingGrade,
                              gradeData: _gradeData,
                              onRatingTap: () =>
                                  _showSessionRatingPicker(context),
                              onDeviceTap: () => _showDevicePicker(context),
                              onNotesChanged: () => setState(() {}),
                              onWeightDecrease: () => _adjustWeight(-1),
                              onWeightIncrease: () => _adjustWeight(1),
                              onBoulderingDecrease: () =>
                                  _adjustBoulderingGrade(-1),
                              onBoulderingIncrease: () =>
                                  _adjustBoulderingGrade(1),
                              onSportClimbingDecrease: () =>
                                  _adjustSportClimbingGrade(-1),
                              onSportClimbingIncrease: () =>
                                  _adjustSportClimbingGrade(1),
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
              isSaving: _isSaving,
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
          size: ResponsiveUtils.responsiveIconSize(
              context, AppIconSizes.titleOverlay),
        ),
        SizedBox(
            width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.smMd)),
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

  Future<void> _handleSave(BuildContext context) async {
    // Show rating dialog first if no rating selected
    if (_selectedRating == null) {
      _showSessionRatingPicker(context);
      // Return early to let user select rating, they can press Save again
      return;
    }

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    // In-flight guard: reject a second tap synchronously before the first
    // await, so a double-tap can't launch a second concurrent save.
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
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
          await ref
              .read(climbingMetricsControllerProvider.notifier)
              .updateClimbingMetrics(
                currentMetrics: metricsState.metrics!,
                weight: _currentWeight,
                boulderingScale: _currentBoulderingScale,
                boulderingGrade: _currentBoulderingGrade,
                sportClimbingScale: _currentSportClimbingScale,
                sportClimbingGrade: _currentSportClimbingGrade,
              );
        } catch (e) {
          // Handle error silently in production - metrics will be saved individually anyway
        }
      }

      // Extract session data from training mode controller
      final trainingState = ref.read(trainingModeControllerProvider);
      final currentSession =
          trainingState.unsavedSession ?? trainingState.currentSession;

      // Extract session data for saving

      if (currentSession != null) {
        try {
          // Use temporal data blob that was captured during session stop
          final temporalDataBlob = currentSession.temporalDataBlob;

          // Save the max pull session with all collected data
          await ref
              .read(maxPullSessionControllerProvider.notifier)
              .saveMaxPullSession(
                userId: user.id,
                sessionRating: _selectedRating!.value,
                deviceId: _selectedDevice?.id,
                notes: _notesController.text.isNotEmpty
                    ? _notesController.text
                    : null,
                currentWeight: _currentWeight != null
                    ? double.parse(_currentWeight!.toStringAsFixed(1))
                    : null,
                boulderingScale: _currentBoulderingScale,
                boulderingGrade: _currentBoulderingGrade,
                sportClimbingScale: _currentSportClimbingScale,
                sportClimbingGrade: _currentSportClimbingGrade,
                maxPullLeft: double.parse(
                    currentSession.leftMaxValue.toStringAsFixed(1)),
                maxPullRight: double.parse(
                    currentSession.rightMaxValue.toStringAsFixed(1)),
                workloadLeft:
                    0.0, // Effort feature removed - kept for DB compatibility
                workloadRight:
                    0.0, // Effort feature removed - kept for DB compatibility
                temporalDataBlob: temporalDataBlob,
              );

          // Clear the unsaved session after successful save
          ref
              .read(trainingModeControllerProvider.notifier)
              .clearUnsavedSession();

          // Check for any errors in saving the session
          final sessionState = ref.read(maxPullSessionControllerProvider);
          if (sessionState.error != null && context.mounted) {
            // Show error but don't prevent navigation - session data is still preserved in training state
            SnackBarService.showWarning(
              context,
              'Warning: ${sessionState.error}',
            );
          }
        } catch (e) {
          // Show error but don't prevent navigation - this is not critical for user flow
          if (context.mounted) {
            SnackBarService.showWarning(
              context,
              'Warning: Failed to save session data',
            );
          }
        }
      }

      if (!context.mounted) return;
      // Training was already stopped when session was preserved - no need to stop again
      if (context.mounted) {
        if (widget.returnToTrainings) {
          // For returnToTrainings flow, we need to pop back through the stack
          // Stack: Trainings -> TrainingSession -> MaxPullSave (current)
          // We want to return to Trainings with a success result

          // Pop the save page first
          Navigator.of(context).pop();
          // Then pop the training session page with success result
          Navigator.of(context).pop(true);
        } else {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      }
    } finally {
      // On success the page has already popped/unmounted, so this is skipped;
      // it only re-enables the button if the page is somehow still mounted.
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _handleNo(BuildContext context) async {
    // Discard the unsaved session and exit the flow
    ref.read(trainingModeControllerProvider.notifier).discardUnsavedSession();
    // Training was already stopped when session was preserved - no need to stop again
    if (context.mounted) {
      if (widget.returnToTrainings) {
        // For returnToTrainings flow, pop back to trainings without success
        // Pop the save page first
        Navigator.of(context).pop();
        // Then pop the training session page with no success result
        Navigator.of(context).pop(false);
      } else {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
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
    final service = ref.read(climbingGradeSessionServiceProvider);
    final result = await service.loadClimbingGradeData();
    setState(() {
      _gradeData = result;
    });
  }

  void _adjustBoulderingGrade(int delta) {
    final newGrade = _metricsService.adjustBoulderingGrade(
      gradeData: _gradeData,
      currentScale: _currentBoulderingScale,
      currentGrade: _currentBoulderingGrade,
      delta: delta,
    );
    if (newGrade != null) {
      setState(() {
        _currentBoulderingGrade = newGrade;
      });
    }
  }

  void _adjustSportClimbingGrade(int delta) {
    final newGrade = _metricsService.adjustSportClimbingGrade(
      gradeData: _gradeData,
      currentScale: _currentSportClimbingScale,
      currentGrade: _currentSportClimbingGrade,
      delta: delta,
    );
    if (newGrade != null) {
      setState(() {
        _currentSportClimbingGrade = newGrade;
      });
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
