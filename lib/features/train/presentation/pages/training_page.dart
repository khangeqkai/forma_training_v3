import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_theme.dart';
import '../train_strings.dart';
import '../training_session_strings.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../home/presentation/widgets/device_pairing_dialog.dart';
import '../../../add/presentation/pages/benchmarks_page.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/services/training_session_validation_service.dart';
import '../controllers/training_profile_controller.dart';
import '../../domain/services/target_load_resolver.dart';
import '../../domain/services/max_pull_statistics_service.dart';
import '../providers/max_pull_data_provider.dart';
import '../providers/max_pull_test_providers.dart';
import '../widgets/training_profile_selector.dart';
import '../widgets/copy_profile_dialog.dart';
import '../widgets/delete_profile_dialog.dart';
import '../widgets/max_pull_freshness_check.dart';
import '../widgets/max_pull_required_dialog.dart';
import '../widgets/pre_training_tare_dialog.dart';
import '../widgets/train_error_dialog.dart';
import '../../../../core/errors/failures.dart';
import 'training_configuration_page.dart';
import 'structured_training_session_page.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../device/domain/entities/training_device_choice.dart';
import '../../../device/domain/entities/ble_device_entity.dart';

class TrainingPage extends ConsumerStatefulWidget {
  const TrainingPage({super.key});

  @override
  ConsumerState<TrainingPage> createState() => _TrainingPageState();
}

class _TrainingPageState extends ConsumerState<TrainingPage> {
  /// Failure code `maxPullStatisticsByDeviceProvider` throws (as a
  /// [NetworkFailure]) when the device genuinely has no max pull.

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProfiles();
    });
  }

  void _loadProfiles() async {
    final authState = ref.read(authControllerProvider);
    if (authState.user != null) {
      // Load training devices FIRST so profile cards can display device names
      await ref
          .read(trainingDeviceControllerProvider.notifier)
          .getUserDevices(authState.user!.id);
      if (!mounted) return;

      // Then load profiles
      ref
          .read(trainingProfileControllerProvider.notifier)
          .loadProfiles(authState.user!.id);
    }
  }

  void _handleAddProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const TrainingConfigurationPage(),
      ),
    );
  }

  Future<void> _handleEdit(TrainingProfileEntity profile) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TrainingConfigurationPage(profile: profile),
      ),
    );
  }

  Future<void> _handleCopy(TrainingProfileEntity profile) async {
    // Get existing profile names for validation
    final profileState = ref.read(trainingProfileControllerProvider);
    final existingNames = profileState.profiles.map((p) => p.name).toList();

    final result = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => CopyProfileDialog(
        originalProfileName: profile.name,
        existingProfileNames: existingNames,
      ),
    );

    if (result != null && result.trim().isNotEmpty) {
      final authState = ref.read(authControllerProvider);
      if (authState.user != null) {
        final copiedProfile = profile.copyWith(
          id: const Uuid().v4(),
          name: result.trim(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await ref
            .read(trainingProfileControllerProvider.notifier)
            .createProfile(copiedProfile);

        if (mounted) {
          final profileState = ref.read(trainingProfileControllerProvider);
          if (profileState.errorMessage == null) {
            SnackBarService.showSuccess(
                context, TrainingSessionStrings.profileCreated(result.trim()));
          } else {
            SnackBarService.showError(context, profileState.errorMessage!);
          }
        }
      }
    }
  }

  Future<void> _handleDelete(TrainingProfileEntity profile) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => DeleteProfileDialog(profileName: profile.name),
    );

    if (confirmed == true) {
      await ref
          .read(trainingProfileControllerProvider.notifier)
          .deleteProfile(profile.id);

      if (mounted) {
        final profileState = ref.read(trainingProfileControllerProvider);
        if (profileState.errorMessage == null) {
          SnackBarService.showSuccess(
              context, TrainingSessionStrings.profileDeleted(profile.name));
        } else {
          SnackBarService.showError(context, profileState.errorMessage!);
        }
      }
    }
  }

  /// Set synchronously on the first tap, so a second tap while the checks
  /// and the device start run can't open a second tare dialog.
  bool _startInProgress = false;

  Future<void> _handleStartTraining(TrainingProfileEntity profile) async {
    if (_startInProgress) return;
    _startInProgress = true;
    try {
      await _startTraining(profile);
    } finally {
      _startInProgress = false;
    }
  }

  Future<void> _startTraining(TrainingProfileEntity profile) async {
    final validationService = TrainingSessionValidationService();
    final deviceState = ref.read(deviceControllerProvider);
    final authState = ref.read(authControllerProvider);

    if (authState.user == null) return;

    // Check device connection
    final isDeviceConnected = deviceState.connectedDevices.isNotEmpty;

    // Check max pull data via the SAME provider the session uses, so the gate
    // and the live target math can never disagree (single source of truth).
    // Only percentage modes need data; manual is always fine.
    bool hasMaxPullData = true;
    MaxPullStatistics? maxPullStats;
    if (profile.targetPowerMode == TargetPowerMode.percentMaxPull ||
        profile.targetPowerMode == TargetPowerMode.percentTodaysMaxPull) {
      // The device name is shown in both max pull dialogs; block if unknown.
      if (_deviceNickname(profile) == null) {
        await _showDeviceMissingDialog();
        return;
      }
      try {
        final stats = await ref.read(
          maxPullStatisticsByDeviceProvider(profile.deviceId).future,
        );
        maxPullStats = stats;
        // Every hand the workout trains needs its own max (today's, for
        // percentTodaysMaxPull): a percent of a missing max has no target.
        final maxes =
            TargetLoadResolver.liveMaxes(profile.targetPowerMode, stats)!;
        hasMaxPullData = TargetLoadResolver.handsTrained(
                profile.sets.map((set) => set.repetitions))
            .every((hand) => maxes.forHand(hand) != null);
      } catch (e) {
        // Only the provider's explicit "no data" failure means no max pull.
        // Anything else is a load failure and must not claim there is none.
        if (e is NetworkFailure && e.code == noMaxPullDataCode) {
          hasMaxPullData = false;
        } else {
          debugPrint('Failed to load max pull statistics: $e');
          await _showMaxPullLoadFailedDialog(profile);
          return;
        }
      }
    }

    // Validate prerequisites
    final validationResult = validationService.validate(
      profile: profile,
      isDeviceConnected: isDeviceConnected,
      hasMaxPullData: hasMaxPullData,
    );

    // Handle validation results
    switch (validationResult) {
      case DeviceNotConnected():
        // Show device pairing dialog
        if (mounted) {
          showDialog(
            context: context,
            builder: (BuildContext context) => const DevicePairingDialog(),
          );
        }
        break;

      case MaxPullDataMissing():
        // Show max pull required dialog with device name
        if (mounted) {
          final deviceName = _deviceNickname(profile)!;

          final shouldMeasure = await showDialog<bool>(
            context: context,
            builder: (BuildContext context) => MaxPullRequiredDialog(
              deviceName: deviceName,
              targetPowerMode: profile.targetPowerMode,
            ),
          );

          if (shouldMeasure == true && mounted) {
            // Navigate to benchmarks page to measure max pull with highlight
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    const BenchmarksPage(highlightMaxPull: true),
              ),
            );
          }
        }
        break;

      case ValidationSuccess():
        // Targets from an old or no-longer-reached best: let the athlete
        // decide before starting.
        if (profile.targetPowerMode == TargetPowerMode.percentMaxPull) {
          if (!mounted) break;
          final outcome = await checkMaxPullFreshness(
            context: context,
            ref: ref,
            profile: profile,
            stats: maxPullStats!,
            deviceName: _deviceNickname(profile)!,
          );
          if (outcome == MaxPullFreshnessOutcome.loadFailed) {
            await _showMaxPullLoadFailedDialog(profile);
          }
          if (outcome != MaxPullFreshnessOutcome.start) break;
        }
        // All validations passed - initialize BLE and show tare dialog
        if (mounted) {
          await _initializeTrainingAndShowTare(profile);
        }
        break;
    }
  }

  /// Nickname of the profile's device, or null when it is not in the list.
  String? _deviceNickname(TrainingProfileEntity profile) {
    return ref
        .read(trainingDeviceControllerProvider)
        .devices
        .where((d) => d.id == profile.deviceId)
        .firstOrNull
        ?.nickname;
  }

  Future<void> _showDeviceMissingDialog() async {
    if (!mounted) return;
    await showDialog<bool>(
      context: context,
      builder: (context) => const TrainErrorDialog(
        title: 'Device not found',
        message: 'The device for this profile is no longer in your list. '
            'Edit the profile and choose a device, then try again.',
      ),
    );
  }

  Future<void> _showMaxPullLoadFailedDialog(
      TrainingProfileEntity profile) async {
    if (!mounted) return;
    final retry = await showDialog<bool>(
      context: context,
      builder: (context) =>
          MaxPullLoadFailedDialog(deviceName: _deviceNickname(profile)!),
    );
    if (retry == true && mounted) {
      // Drop the failed result so the retry re-reads from the server.
      ref.invalidate(maxPullStatisticsByDeviceProvider(profile.deviceId));
      ref.invalidate(maxPullTestsByDeviceProvider(profile.deviceId));
      await _startTraining(profile);
    }
  }

  /// Initialize training and show tare dialog (same pattern as structured training)
  Future<void> _initializeTrainingAndShowTare(
      TrainingProfileEntity profile) async {
    final BleDeviceEntity? connectedDevice;
    try {
      connectedDevice = ref.read(deviceControllerProvider).trainingDevice;
    } on SeveralDevicesConnected catch (e) {
      if (mounted) SnackBarService.showWarning(context, e.message);
      return;
    }

    if (connectedDevice == null) {
      if (mounted) {
        SnackBarService.showWarning(
            context, TrainingSessionStrings.noDeviceConnected);
      }
      return;
    }

    try {
      // Initialize and start training mode BEFORE showing tare dialog
      final trainingController =
          ref.read(trainingModeControllerProvider.notifier);
      await trainingController.initializeWithDevice(connectedDevice.id);
      await trainingController.startTrainingMode(
        connectedDevice.id,
        trainingType: 'structured_training',
      );

      // Show tare dialog AFTER training is initialized but BEFORE navigation
      if (mounted) {
        _showTareDialog(profile);
      } else {
        // The page left while the device was starting: stop it again
        await trainingController.stopTrainingMode();
      }
    } catch (e) {
      debugPrint('Failed to start training: $e');
      if (mounted) {
        SnackBarService.showError(
          context,
          TrainingSessionStrings.startTrainingFailed,
          action: SnackBarAction(
            label: TrainStrings.tryAgain,
            onPressed: () => _handleStartTraining(profile),
          ),
        );
      }
    }
  }

  /// Show tare dialog with live BLE data
  void _showTareDialog(TrainingProfileEntity profile) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) => PreTrainingTareDialog(
        onContinue: () async {
          Navigator.of(context).pop(); // Close tare dialog
          await _continueToTraining(profile);
        },
        onCancel: () async {
          Navigator.of(context).pop(); // Close tare dialog
          await _cancelTraining();
        },
        onDeviceLost: () async {
          Navigator.of(context).pop(); // Close tare dialog
          await _cancelTraining();
          if (!mounted) return;
          SnackBarService.showWarning(
              this.context, TrainingSessionStrings.deviceLostBeforeStart);
        },
      ),
    );
  }

  /// Continue to training session page after tare
  Future<void> _continueToTraining(TrainingProfileEntity profile) async {
    // Training is already initialized and running, just navigate
    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => StructuredTrainingSessionPage(profile: profile),
        ),
      );
    }
  }

  /// Cancel training and clean up
  Future<void> _cancelTraining() async {
    try {
      await ref
          .read(trainingModeControllerProvider.notifier)
          .stopTrainingMode();
    } catch (e) {
      debugPrint('Error stopping training: $e');
    }
  }

  Future<void> _handleReorderProfiles(int oldIndex, int newIndex) async {
    final authState = ref.read(authControllerProvider);
    if (authState.user == null) return;

    final profileState = ref.read(trainingProfileControllerProvider);
    final success = await ref
        .read(trainingProfileControllerProvider.notifier)
        .reorderProfiles(
            profileState.profiles, oldIndex, newIndex, authState.user!.id);

    if (!success && mounted) {
      SnackBarService.showError(
          context, TrainingSessionStrings.saveProfileOrderFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(trainingProfileControllerProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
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
        child: Stack(
          children: [
            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.pageContent),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Fixed header section
                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.pageContent)),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: ResponsiveUtils.responsiveIconSize(
                              context, AppIconSizes.lg),
                          height: ResponsiveUtils.responsiveIconSize(
                              context, AppIconSizes.lg),
                          decoration: const BoxDecoration(
                            color: Colors.transparent,
                          ),
                          child: Icon(
                            Icons.fitness_center,
                            color: Theme.of(context).colorScheme.primary,
                            size: ResponsiveUtils.responsiveIconSize(
                                context, AppIconSizes.md),
                          ),
                        ),
                        SizedBox(
                            width: ResponsiveUtils.responsiveSpacing(
                                context, AppSpacing.md)),
                        Expanded(
                          child: Text(
                            TrainingSessionStrings.trainingTitle,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                        ),
                        SizedBox(
                            width: ResponsiveUtils.responsiveSpacing(
                                context, AppSpacing.md)),
                        const PairDeviceButton(),
                      ],
                    ),

                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.chartBaseline)),

                    // Scrollable profiles section
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            profileState.isLoading
                                ? const Center(
                                    child: CircularProgressIndicator())
                                : TrainingProfileSelector(
                                    onTap: _handleStartTraining,
                                    onEdit: _handleEdit,
                                    onCopy: _handleCopy,
                                    onDelete: _handleDelete,
                                    onReorder: _handleReorderProfiles,
                                  ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            UnifiedBottomBar.backAndAdd(
              onBack: () => Navigator.of(context).pop(),
              onAdd: profileState.isLoading ? () {} : _handleAddProfile,
            ),
          ],
        ),
      ),
    );
  }
}
