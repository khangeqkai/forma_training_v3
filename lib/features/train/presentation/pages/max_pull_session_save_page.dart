import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../training_session_strings.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../../core/widgets/browser_leave_guard.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import '../../../climbing_metrics/presentation/controllers/climbing_metrics_controller.dart';
import '../../domain/entities/session_rating_entity.dart';
import '../widgets/save_page_exit_guard.dart';
import '../widgets/max_pull_discard_dialog.dart';
import '../widgets/max_pull_save_form_fields.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../../core/widgets/metrics_load_error_panel.dart';
import '../../../profile/domain/entities/climbing_grade_entity.dart';
import '../../domain/services/climbing_grade_session_service.dart';
import '../services/max_pull_save_modal_handler.dart';
import '../services/max_pull_metrics_adjustment_service.dart';
import '../controllers/max_pull_session_controller.dart';
import '../../../../core/widgets/glass_dialog_route.dart';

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
    extends ConsumerState<MaxPullSessionSavePage> with BrowserLeaveGuard {
  SessionRating? _selectedRating;
  TrainingDeviceEntity? _selectedDevice;
  late TextEditingController _notesController;
  late FocusNode _notesFocusNode;
  late MaxPullSaveModalHandler _modalHandler;
  late MaxPullMetricsAdjustmentService _metricsService;
  double? _currentWeight;

  // True when the user's climbing metrics genuinely failed to load (offline on
  // an un-synced device, or a DB/server error). We surface a retry instead of
  // fabricating a bodyweight — NO-FALLBACK policy. While metrics are still
  // loading this is false and [_currentWeight] is null.
  bool _metricsLoadFailed = false;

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
      if (!mounted) return;
      final deviceState = ref.read(trainingDeviceControllerProvider);

      if (deviceState.customDevicesError != null) {
        SnackBarService.showWarning(
          context,
          "Couldn't load your custom devices. Only the standard device is available.",
        );
      }

      if (deviceState.devices.isNotEmpty && _selectedDevice == null) {
        TrainingDeviceEntity? targetDevice;

        // First priority: Use preferredDeviceId if provided (from structured
        // training profile). If that device isn't available, leave the choice
        // to the user rather than recording the session on another device.
        if (widget.preferredDeviceId != null) {
          targetDevice = deviceState.devices
              .where((device) => device.id == widget.preferredDeviceId)
              .firstOrNull;
        } else {
          // Suggest the usual 20 mm test edge when there is one. Otherwise
          // nothing is pre-selected and the user picks: Save requires it.
          final devices = deviceState.devices;
          bool named(TrainingDeviceEntity device, String part) =>
              device.nickname.toLowerCase().contains(part);
          targetDevice = devices
                  .where((d) =>
                      named(d, 'due') &&
                      named(d, '20mm') &&
                      named(d, 'true edge'))
                  .firstOrNull ??
              devices
                  .where((d) => d.sizeMm == 20 && named(d, 'due'))
                  .firstOrNull ??
              devices.where((d) => d.sizeMm == 20).firstOrNull;
        }

        setState(() {
          _selectedDevice = targetDevice;
        });
      }
    }
  }

  Future<void> _loadUserClimbingMetrics() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    setState(() => _metricsLoadFailed = false);

    await ref
        .read(climbingMetricsControllerProvider.notifier)
        .getClimbingMetrics(user.id);
    if (!mounted) return;

    // getClimbingMetrics awaits the read and updates state before returning, so
    // the result is available now (no race, no delay needed). Detect failure via
    // `error`, not `metrics != null`: the keepAlive controller can hold a stale
    // metrics row from an earlier load (e.g. the profile screen), so a genuine
    // reload failure (offline/DB error) leaves `metrics` non-null. We surface a
    // retry on any error — never fabricate or silently reuse a stale bodyweight.
    final metricsState = ref.read(climbingMetricsControllerProvider);
    final metrics = metricsState.metrics;

    if (metricsState.error == null && metrics != null) {
      setState(() {
        _currentWeight = metrics.weightKg;
        _currentBoulderingScale = metrics.boulderingScale;
        _currentBoulderingGrade = metrics.boulderingGrade;
        _currentSportClimbingScale = metrics.sportClimbingScale;
        _currentSportClimbingGrade = metrics.sportClimbingGrade;
      });
    } else {
      setState(() => _metricsLoadFailed = true);
    }
  }

  /// System and browser back may not leave the session unsaved: the user
  /// either saves or confirms the discard.
  @override
  Widget build(BuildContext context) {
    return SavePageExitGuard(
      isSaving: () => _isSaving,
      onDiscardConfirmed: () => _handleNo(context),
      confirmDialog: () => const MaxPullDiscardDialog(),
      child: _buildPage(context),
    );
  }

  Widget _buildPage(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: false, // Prevent automatic resizing
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.backgroundTop, // Auth gradient start
              AppColors.backgroundBottom, // Auth gradient end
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
                  // Scrollable form content (or loading / load-error state)
                  Expanded(child: _buildMetricsBody(context)),
                ],
              ),
            ),
            // Bottom navigation bar positioned outside SafeArea (like main navigation)
            UnifiedBottomBar.saveOrDiscard(
              onSave: () => _handleSave(context),
              onDiscard: _confirmDiscard,
              isSaving: _isSaving,
            ),
          ],
        ),
      ),
    );
  }

  /// Body of the save screen: the form once the user's bodyweight has loaded, a
  /// loader while it loads, or a retry panel if the load genuinely failed. We
  /// never render the form with a fabricated weight.
  Widget _buildMetricsBody(BuildContext context) {
    if (_metricsLoadFailed) {
      return MetricsLoadErrorPanel(onRetry: _loadUserClimbingMetrics);
    }
    if (_currentWeight == null) {
      return const Center(child: CircularProgressIndicator());
    }
    // Only the two maxes: other training state changes leave the form alone
    final maxes = ref.watch(trainingModeControllerProvider.select((s) {
      final session = s.unsavedSession ?? s.currentSession;
      return session == null
          ? null
          : (left: session.leftMaxValue, right: session.rightMaxValue);
    }));
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: BottomBarGeometry.of(context).contentClearance,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: ResponsiveUtils.responsiveSpacing(
              context, AppSpacing.pageContent),
        ),
        child: MaxPullSaveFormFields(
          leftMaxKg: maxes?.left,
          rightMaxKg: maxes?.right,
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
          color: Theme.of(context).colorScheme.onSurface,
          size: ResponsiveUtils.responsiveIconSize(
              context, AppIconSizes.lg),
        ),
        SizedBox(
            width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        Text(
          TrainingSessionStrings.maxPullSave,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }

  Future<void> _handleSave(BuildContext context) async {
    // No rating yet: ask for one, then carry on saving. Closing the picker
    // without a rating stops here.
    if (_selectedRating == null) {
      await _showSessionRatingPicker(context);
      if (!context.mounted || _selectedRating == null) return;
    }

    // Block save until the real bodyweight is available — never persist a
    // missing/fabricated weight. With the load-error UI this button is normally
    // unreachable while weight is null, but guard here too as a safety net.
    if (_currentWeight == null) {
      SnackBarService.showError(
        context,
        "Couldn't load your bodyweight. Tap Retry before saving.",
      );
      return;
    }

    final device = _selectedDevice;
    if (device == null) {
      SnackBarService.showError(
          context, TrainingSessionStrings.selectDeviceToSave);
      _showDevicePicker(context);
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

        // updateClimbingMetrics records failures in its error state rather than
        // throwing, so check that — never swallow it. Persisting the profile
        // metrics is best-effort and must not block saving the session.
        final metricsError =
            ref.read(climbingMetricsControllerProvider).error;
        if (metricsError != null) {
          debugPrint(
              '⚠️ [MaxPullSave] Failed to update climbing metrics: $metricsError');
          if (context.mounted) {
            SnackBarService.showWarning(
              context,
              "Couldn't update your profile metrics, but saving the session.",
            );
          }
        }
      }

      // Extract session data from training mode controller
      final trainingState = ref.read(trainingModeControllerProvider);
      final currentSession =
          trainingState.unsavedSession ?? trainingState.currentSession;

      // No in-memory session to persist. Surface it and stay on the page
      // rather than navigating away as if the save had succeeded.
      if (currentSession == null) {
        if (context.mounted) {
          SnackBarService.showError(
            context,
            'No session data to save. Please retry or discard.',
          );
        }
        return;
      }

      // Save the max pull session with all collected data.
      final temporalDataBlob = currentSession.temporalDataBlob;
      final saveResult = await ref
          .read(maxPullSessionControllerProvider.notifier)
          .saveMaxPullSession(
            userId: user.id,
            sessionRating: _selectedRating!.value,
            deviceId: device.id,
            notes:
                _notesController.text.isNotEmpty ? _notesController.text : null,
            currentWeight: _currentWeight != null
                ? double.parse(_currentWeight!.toStringAsFixed(1))
                : null,
            boulderingScale: _currentBoulderingScale,
            boulderingGrade: _currentBoulderingGrade,
            sportClimbingScale: _currentSportClimbingScale,
            sportClimbingGrade: _currentSportClimbingGrade,
            maxPullLeft:
                double.parse(currentSession.leftMaxValue.toStringAsFixed(1)),
            maxPullRight:
                double.parse(currentSession.rightMaxValue.toStringAsFixed(1)),
            workloadLeft:
                0.0, // Effort feature removed - kept for DB compatibility
            workloadRight:
                0.0, // Effort feature removed - kept for DB compatibility
            temporalDataBlob: temporalDataBlob,
          );

      // Save failed: keep the in-memory session intact, stay on the page, and
      // surface the real error. The `finally` re-enables the button so a re-tap
      // retries; Discard remains available to cancel. NEVER clear or navigate
      // here — that would silently lose the unsaved session.
      if (saveResult is MaxPullSaveFailed) {
        if (context.mounted) {
          SnackBarService.showError(
            context,
            'Failed to save session: ${saveResult.message}',
          );
        }
        return;
      }

      // Success: only now is it safe to drop the in-memory session.
      ref.read(trainingModeControllerProvider.notifier).clearUnsavedSession();

      if (!context.mounted) return;
      // Training was already stopped when session was preserved - no need to stop again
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
    } finally {
      // On success the page has already popped/unmounted, so this is skipped;
      // it only re-enables the button if the page is somehow still mounted.
      if (mounted) setState(() => _isSaving = false);
    }
  }

  /// The X: asks first, like back does, then discards.
  Future<void> _confirmDiscard() async {
    final discard = await showGlassDialog<bool>(
      context: context,
      builder: (_) => const MaxPullDiscardDialog(),
    );
    if (discard != true || !mounted) return;
    await _handleNo(context);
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

  Future<void> _showSessionRatingPicker(BuildContext context) async {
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

  void _adjustWeight(int delta) {
    final base = _currentWeight;
    // Arrows only render once a real weight has loaded.
    if (base == null) {
      return;
    }
    // Synchronous, so quick taps each build on the last; saved with the session
    setState(() {
      _currentWeight =
          _metricsService.adjustWeight(currentWeight: base, delta: delta);
    });
  }

  Future<void> _loadClimbingGradeData() async {
    final service = ref.read(climbingGradeSessionServiceProvider);
    final result = await service.loadClimbingGradeData();
    if (!mounted) return;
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
