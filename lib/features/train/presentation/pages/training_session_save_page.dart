import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import '../../../climbing_metrics/presentation/controllers/climbing_metrics_controller.dart';
import '../../../profile/domain/entities/climbing_grade_entity.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../domain/entities/session_rating_entity.dart';
import '../../domain/services/climbing_grade_session_service.dart';
import '../controllers/training_session_save_controller.dart';
import '../providers/training_profile_providers.dart';
import '../services/max_pull_save_modal_handler.dart';
import '../services/max_pull_metrics_adjustment_service.dart';
import '../widgets/structured_training_save_form_fields.dart';
import '../widgets/discard_confirmation_dialog.dart';

/// Page shown after completing a training session
/// Allows user to save or discard the session data with full metadata
class TrainingSessionSavePage extends ConsumerStatefulWidget {
  final String profileId;
  final String sessionTempId;

  const TrainingSessionSavePage({
    super.key,
    required this.profileId,
    required this.sessionTempId,
  });

  @override
  ConsumerState<TrainingSessionSavePage> createState() =>
      _TrainingSessionSavePageState();
}

class _TrainingSessionSavePageState
    extends ConsumerState<TrainingSessionSavePage> {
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
        // Get the training profile to find its associated device
        final profileAsync =
            ref.read(trainingProfileByIdProvider(profileId: widget.profileId));
        await profileAsync.when(
          data: (profile) async {
            if (profile?.deviceId != null) {
              // Auto-select the device associated with the training profile
              final targetDevice = deviceState.devices.firstWhere(
                (device) => device.id == profile!.deviceId,
                orElse: () => deviceState.devices.first,
              );
              setState(() {
                _selectedDevice = targetDevice;
              });
            } else {
              // No device in profile, select first available
              setState(() {
                _selectedDevice = deviceState.devices.first;
              });
            }
          },
          loading: () {},
          error: (_, __) {},
        );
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

  Future<void> _loadClimbingGradeData() async {
    final service = ref.read(climbingGradeSessionServiceProvider);
    final result = await service.loadClimbingGradeData();
    setState(() {
      _gradeData = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync =
        ref.watch(trainingProfileByIdProvider(profileId: widget.profileId));

    return PopScope(
      canPop: true,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: false,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Theme.of(context).colorScheme.primaryContainer,
                Theme.of(context).colorScheme.secondary,
              ],
            ),
          ),
          child: profileAsync.when(
            data: (profile) {
              if (profile == null) {
                return const Center(child: Text('Profile not found'));
              }
              return _buildContent(context, profile);
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text('Error: $error')),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, TrainingProfileEntity profile) {
    return Stack(
      children: [
        // Main content with SafeArea containing the title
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
                        // Check weight instead of scales since defaults may be set first
                        if (metricsState.metrics != null &&
                            _currentWeight == null) {
                          final metrics = metricsState.metrics!;
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            setState(() {
                              _currentWeight = metrics.weightKg;
                              _currentBoulderingScale = metrics.boulderingScale;
                              _currentBoulderingGrade = metrics.boulderingGrade;
                              _currentSportClimbingScale =
                                  metrics.sportClimbingScale;
                              _currentSportClimbingGrade =
                                  metrics.sportClimbingGrade;
                            });
                          });
                        }

                        return StructuredTrainingSaveFormFields(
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
                          onBoulderingDecrease: () =>
                              _adjustBoulderingGrade(-1),
                          onBoulderingIncrease: () => _adjustBoulderingGrade(1),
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
        // Bottom buttons positioned outside SafeArea
        UnifiedBottomBar.saveOrDiscard(
          onSave: () => _handleSave(profile),
          onDiscard: _handleDiscard,
          isSaving: _isSaving,
        ),
      ],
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
          'Training Save',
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

  Future<void> _handleSave(TrainingProfileEntity profile) async {
    // Show rating dialog first if no rating selected
    if (_selectedRating == null) {
      _showSessionRatingPicker(context);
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
          // Handle error silently - metrics will be saved individually anyway
        }
      }

      // Persist the session via the controller (all DB work lives in the
      // data layer). Snackbars + navigation stay here as presentation concerns.
      final result = await ref
          .read(trainingSessionSaveControllerProvider.notifier)
          .saveSession(
            userId: user.id,
            sessionTempId: widget.sessionTempId,
            profile: profile,
            device: _selectedDevice,
            sessionRating: _selectedRating?.value,
            notes: _notesController.text.isNotEmpty ? _notesController.text : null,
            currentWeight: _currentWeight,
            boulderingScale: _currentBoulderingScale,
            boulderingGrade: _currentBoulderingGrade,
            sportClimbingScale: _currentSportClimbingScale,
            sportClimbingGrade: _currentSportClimbingGrade,
          );

      if (!mounted) return;

      result.fold(
        (failure) {
          SnackBarService.showError(
            context,
            'Failed to save session: ${failure.message}',
          );
        },
        (_) {
          SnackBarService.showSuccess(
            context,
            'Training session saved!',
          );

          // Navigate back to home/training list
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
      );
    } finally {
      // Re-enable the button on error (page stays). On success the page has
      // already popped/unmounted, so the guarded setState is skipped.
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _handleDiscard() async {
    // Show styled confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) => const DiscardConfirmationDialog(),
    );

    if (confirmed != true || !mounted) return;

    final result = await ref
        .read(trainingSessionSaveControllerProvider.notifier)
        .discardSession(widget.sessionTempId);

    if (!mounted) return;

    result.fold(
      (failure) {
        SnackBarService.showError(
          context,
          'Failed to discard session: ${failure.message}',
        );
      },
      (_) {
        SnackBarService.showInfo(
          context,
          'Training session discarded',
        );

        // Navigate back to home/training list
        Navigator.of(context).popUntil((route) => route.isFirst);
      },
    );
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
