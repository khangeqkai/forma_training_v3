import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../../powersync.dart';
import '../../../../models/schema.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import '../../../climbing_metrics/presentation/controllers/climbing_metrics_controller.dart';
import '../../../profile/domain/entities/climbing_grade_entity.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../domain/entities/session_rating_entity.dart';
import '../../domain/services/climbing_grade_session_service.dart';
import '../../domain/services/training_snapshot_service.dart';
import '../../domain/services/training_completion_service.dart';
import '../providers/training_profile_providers.dart';
import '../providers/max_pull_data_provider.dart';
import '../services/max_pull_save_modal_handler.dart';
import '../services/max_pull_metrics_adjustment_service.dart';
import '../widgets/structured_training_save_form_fields.dart';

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
        // Get the training profile to find its associated device
        final profileAsync = ref.read(trainingProfileByIdProvider(profileId: widget.profileId));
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

  Future<void> _loadClimbingGradeData() async {
    final service = ref.read(climbingGradeSessionServiceProvider);
    final result = await service.loadClimbingGradeData();
    setState(() {
      _gradeData = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(
        trainingProfileByIdProvider(profileId: widget.profileId));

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
                        // Check weight instead of scales since defaults may be set first
                        if (metricsState.metrics != null && _currentWeight == null) {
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
        // Bottom buttons positioned outside SafeArea
        UnifiedBottomBar.saveOrDiscard(
          onSave: () => _handleSave(profile),
          onDiscard: _handleDiscard,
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
          size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.titleOverlay),
        ),
        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.smMd)),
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
        await ref.read(climbingMetricsControllerProvider.notifier).updateClimbingMetrics(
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

    try {
      debugPrint('💾 [SavePage] Starting save transaction...');

      // Query local records to get session data
      final localRecords = await db.getAll(
        'SELECT * FROM $trainingBreakdownLocalTable WHERE session_temp_id = ? ORDER BY started_at ASC',
        [widget.sessionTempId],
      );

      // Build completion_map for detailed rep-by-rep tracking
      final completionMapJson = TrainingCompletionService.createCompletionMap(
        profile: profile,
        breakdownRecords: localRecords,
      );

      // Calculate session summary from completion_map
      final completedReps = TrainingCompletionService.calculateCompletedReps(
        completionMapJson: completionMapJson,
        profile: profile,
      );
      final totalWorkReps = profile.workRepCount;
      final allRepsCompleted = completedReps >= totalWorkReps;

      // Calculate actual session duration from first rep start to last rep end with 1 decimal precision
      double sessionDuration = 0.0;
      DateTime? sessionStartTime;
      DateTime? sessionEndTime;

      if (localRecords.isNotEmpty) {
        final firstRepStart = DateTime.parse(localRecords.first['started_at'] as String);
        final lastRepEnd = DateTime.parse(localRecords.last['completed_at'] as String);
        final sessionDurationMillis = lastRepEnd.difference(firstRepStart).inMilliseconds;
        sessionDuration = double.parse((sessionDurationMillis / 1000).toStringAsFixed(1));
        sessionStartTime = firstRepStart;
        sessionEndTime = lastRepEnd;
        debugPrint('⏱️ [SavePage] Actual session duration: ${sessionDuration}s (from ${localRecords.length} reps)');
        debugPrint('⏱️ [SavePage] Session times: start=$sessionStartTime, end=$sessionEndTime');
      } else {
        debugPrint('⚠️ [SavePage] No breakdown records found - using 0 duration');
      }

      final sessionId = const Uuid().v4();
      final userId = user.id;

      debugPrint('📊 [SavePage] Session summary: completedReps=$completedReps, allRepsCompleted=$allRepsCompleted, duration=${sessionDuration}s, completionMap=$completionMapJson');

      // Build compact array-based snapshots using TrainingSnapshotService
      String? deviceSnapshotJson;
      if (_selectedDevice != null) {
        // Query latest max pull statistics for device to include historical context
        try {
          final maxPullStats = await ref.read(
            maxPullStatisticsByDeviceProvider(
              _selectedDevice!.id,
            ).future,
          );

          debugPrint('📊 [SavePage] Max pull data for device ${_selectedDevice!.nickname}: L=${maxPullStats.leftHandMax}, R=${maxPullStats.rightHandMax}');

          deviceSnapshotJson = TrainingSnapshotService.createDeviceSnapshot(
            _selectedDevice!,
            maxLeftKg: maxPullStats.leftHandMax,
            maxRightKg: maxPullStats.rightHandMax,
          );
        } catch (e) {
          // No max pull data available for this device - save without it
          debugPrint('⚠️ [SavePage] No max pull data found for device ${_selectedDevice!.nickname}: $e');
          deviceSnapshotJson = TrainingSnapshotService.createDeviceSnapshot(
            _selectedDevice!,
            maxLeftKg: null,
            maxRightKg: null,
          );
        }
      }

      // Build compact climbing metrics snapshot (array format)
      String? climbingMetricsSnapshotJson = TrainingSnapshotService.createClimbingMetricsSnapshot(
        weightKg: _currentWeight,
        boulderingScale: _currentBoulderingScale,
        boulderingGrade: _currentBoulderingGrade,
        sportClimbingScale: _currentSportClimbingScale,
        sportClimbingGrade: _currentSportClimbingGrade,
      );

      // Build compact training profile snapshot (abbreviated keys)
      final trainingProfileSnapshotJson = TrainingSnapshotService.createTrainingProfileSnapshot(profile);

      // Insert training_session record with all metadata
      await db.execute(
        '''
        INSERT INTO $trainingSessionTable
        (id, user_id, training_profile_snapshot,
         session_rating, device_snapshot, notes, climbing_metrics_snapshot,
         completion_map, actual_duration_seconds, all_reps_completed,
         started_at, completed_at, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ''',
        [
          sessionId,
          userId,
          trainingProfileSnapshotJson,
          _selectedRating?.value,
          deviceSnapshotJson,
          _notesController.text.isNotEmpty ? _notesController.text : null,
          climbingMetricsSnapshotJson,
          completionMapJson,
          sessionDuration,
          allRepsCompleted ? 1 : 0,
          sessionStartTime?.toIso8601String() ?? DateTime.now().toIso8601String(),
          sessionEndTime?.toIso8601String() ?? DateTime.now().toIso8601String(),
          DateTime.now().toIso8601String(),
          DateTime.now().toIso8601String(),
        ],
      );

      debugPrint('✅ [SavePage] Training session record inserted');

      debugPrint(
          '📋 [SavePage] Copying ${localRecords.length} breakdown records to synced table');

      // Insert each record with proper UUID and user_id
      for (final record in localRecords) {
        await db.execute(
          '''
          INSERT INTO $trainingBreakdownTable
          (id, user_id, session_id, set_index, rep_index, rep_type, actual_duration_seconds,
           actual_max_force, actual_avg_force, time_above_target_seconds,
           rep_outcome, temporal_blob_data, started_at, completed_at, created_at)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
          ''',
          [
            const Uuid().v4(),
            userId,
            sessionId,
            record['set_index'],
            record['rep_index'],
            record['rep_type'], // 'work' or 'rest'
            record['actual_duration_seconds'],
            record['actual_max_force'],
            record['actual_avg_force'],
            record['time_above_target_seconds'],
            record['rep_outcome'],
            record['temporal_blob_data'],
            record['started_at'],
            record['completed_at'],
            DateTime.now().toIso8601String(),
          ],
        );
      }

      debugPrint('✅ [SavePage] All breakdown records copied to synced table');

      // Clear local table
      await db.execute(
        'DELETE FROM $trainingBreakdownLocalTable WHERE session_temp_id = ?',
        [widget.sessionTempId],
      );

      debugPrint('🧹 [SavePage] Local breakdown records cleared');

      debugPrint(
          '✅ [SavePage] Session saved successfully! PowerSync will auto-upload.');

      if (mounted) {
        // Show success message
        SnackBarService.showSuccess(
          context,
          'Training session saved!',
        );

        // Navigate back to home/training list
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      debugPrint('❌ [SavePage] Failed to save session: $e');

      if (mounted) {
        SnackBarService.showError(
          context,
          'Failed to save session: $e',
        );
      }
    }
  }

  Future<void> _handleDiscard() async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard Session?'),
        content: const Text(
          'Are you sure you want to discard this training session? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Discard'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      debugPrint('🗑️ [SavePage] Discarding session...');

      // Delete all local data
      await db.execute(
        'DELETE FROM $trainingBreakdownLocalTable WHERE session_temp_id = ?',
        [widget.sessionTempId],
      );

      debugPrint('✅ [SavePage] Session discarded successfully');

      if (mounted) {
        SnackBarService.showInfo(
          context,
          'Training session discarded',
        );

        // Navigate back to home/training list
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      debugPrint('❌ [SavePage] Failed to discard session: $e');

      if (mounted) {
        SnackBarService.showError(
          context,
          'Failed to discard session: $e',
        );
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
