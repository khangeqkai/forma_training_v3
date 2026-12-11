import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../training_session_strings.dart';
import '../../../../core/widgets/browser_leave_guard.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../../core/widgets/metrics_load_error_panel.dart';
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
import '../widgets/save_page_exit_guard.dart';
import '../../../analytics/presentation/pages/training_session_overview_page.dart';
import '../../../../core/widgets/glass_dialog_route.dart';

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
    extends ConsumerState<TrainingSessionSavePage> with BrowserLeaveGuard {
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
        // Pre-select the workout's own device. If the workout has none, or
        // it isn't available, the user picks one: Save requires it, and a
        // session is never recorded on a guessed device.
        final TrainingProfileEntity? profile;
        try {
          profile = await ref.read(
              trainingProfileByIdProvider(profileId: widget.profileId).future);
        } catch (_) {
          // The page body watches the same read and shows its error in
          // place of the form, so there is nothing to pre-select
          return;
        }
        if (!mounted || _selectedDevice != null) return;
        final targetDevice = deviceState.devices
            .where((device) => device.id == profile?.deviceId)
            .firstOrNull;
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

  Future<void> _loadClimbingGradeData() async {
    final service = ref.read(climbingGradeSessionServiceProvider);
    final result = await service.loadClimbingGradeData();
    if (!mounted) return;
    setState(() {
      _gradeData = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync =
        ref.watch(trainingProfileByIdProvider(profileId: widget.profileId));

    return SavePageExitGuard(
      isSaving: () => _isSaving,
      onDiscardConfirmed: _discard,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: false,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.backgroundTop,
                AppColors.backgroundBottom,
              ],
            ),
          ),
          child: profileAsync.when(
            data: (profile) {
              if (profile == null) {
                return const Center(child: Text(TrainingSessionStrings.profileNotFound));
              }
              return _buildContent(context, profile);
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) =>
                Center(child: Text(TrainingSessionStrings.loadError('$error'))),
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
              // Scrollable form content (or loading / load-error state)
              Expanded(child: _buildMetricsBody(context)),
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
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: BottomBarGeometry.of(context).contentClearance,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: ResponsiveUtils.responsiveSpacing(
              context, AppSpacing.pageContent),
        ),
        child: StructuredTrainingSaveFormFields(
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
          TrainingSessionStrings.trainingSave,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }

  Future<void> _handleSave(TrainingProfileEntity profile) async {
    // No rating yet: ask for one, then carry on saving. Closing the picker
    // without a rating stops here.
    if (_selectedRating == null) {
      await _showSessionRatingPicker(context);
      if (!mounted || _selectedRating == null) return;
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
        final metricsError = ref.read(climbingMetricsControllerProvider).error;
        if (metricsError != null) {
          debugPrint(
              '⚠️ [SaveSession] Failed to update climbing metrics: $metricsError');
          if (mounted) {
            SnackBarService.showWarning(
              context,
              "Couldn't update your profile metrics, but saving the session.",
            );
          }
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
            device: device,
            sessionRating: _selectedRating?.value,
            notes:
                _notesController.text.isNotEmpty ? _notesController.text : null,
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
        (sessionId) {
          SnackBarService.showSuccess(
            context,
            'Training session saved!',
          );

          // Show the new session's overview, with Home underneath it, so
          // the comparison with earlier runs is the first thing seen.
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (_) => TrainingSessionOverviewPage(sessionId: sessionId),
            ),
            (route) => route.isFirst,
          );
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
    final confirmed = await showGlassDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) => const DiscardConfirmationDialog(),
    );

    if (confirmed != true || !mounted) return;
    await _discard();
  }

  /// Deletes the session's recorded reps and leaves for the training list.
  /// Holds [_isSaving] while it runs, so Save can't start on rows being
  /// deleted and a second confirm can't discard twice.
  Future<void> _discard() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    final result = await ref
        .read(trainingSessionSaveControllerProvider.notifier)
        .discardSession(widget.sessionTempId);

    if (!mounted) return;
    setState(() => _isSaving = false);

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
