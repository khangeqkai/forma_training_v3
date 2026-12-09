import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/theme_provider.dart';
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
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../domain/services/max_pull_freshness_service.dart';
import '../../domain/services/max_pull_statistics_service.dart';
import '../providers/max_pull_data_provider.dart';
import '../providers/max_pull_test_providers.dart';
import '../widgets/training_profile_selector.dart';
import '../widgets/copy_profile_dialog.dart';
import '../widgets/delete_profile_dialog.dart';
import '../widgets/max_pull_freshness_dialog.dart';
import '../widgets/max_pull_required_dialog.dart';
import '../widgets/pre_training_tare_dialog.dart';
import '../widgets/train_error_dialog.dart';
import '../../../../core/errors/failures.dart';
import 'training_configuration_page.dart';
import 'structured_training_session_page.dart';

class TrainingPage extends ConsumerStatefulWidget {
  const TrainingPage({super.key});

  @override
  ConsumerState<TrainingPage> createState() => _TrainingPageState();
}

class _TrainingPageState extends ConsumerState<TrainingPage> {
  /// Failure code `maxPullStatisticsByDeviceProvider` throws (as a
  /// [NetworkFailure]) when the device genuinely has no max pull.
  static const _noMaxPullDataCode = 'no_device_data_error';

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
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Profile "${result.trim()}" created',
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.onSurface),
                ),
                backgroundColor: Theme.of(context).colorScheme.surface,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  profileState.errorMessage!,
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.onErrorContainer),
                ),
                backgroundColor: Theme.of(context).colorScheme.errorContainer,
              ),
            );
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Profile "${profile.name}" deleted',
                style:
                    TextStyle(color: Theme.of(context).colorScheme.onSurface),
              ),
              backgroundColor: Theme.of(context).colorScheme.surface,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                profileState.errorMessage!,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onErrorContainer),
              ),
              backgroundColor: Theme.of(context).colorScheme.errorContainer,
            ),
          );
        }
      }
    }
  }

  Future<void> _handleStartTraining(TrainingProfileEntity profile) async {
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
        // percentMaxPull: provider already throws if no all-time data exists.
        // percentTodaysMaxPull: additionally require a session recorded today.
        hasMaxPullData =
            profile.targetPowerMode == TargetPowerMode.percentTodaysMaxPull
                ? stats.todaysMax != null
                : true;
      } catch (e) {
        // Only the provider's explicit "no data" failure means no max pull.
        // Anything else is a load failure and must not claim there is none.
        if (e is NetworkFailure && e.code == _noMaxPullDataCode) {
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
        if (profile.targetPowerMode == TargetPowerMode.percentMaxPull &&
            !await _confirmMaxPullFreshness(profile, maxPullStats!)) {
          break;
        }
        // All validations passed - initialize BLE and show tare dialog
        if (mounted) {
          await _initializeTrainingAndShowTare(profile);
        }
        break;
    }
  }

  /// Checks how current the max behind the targets is. Returns true to start.
  /// [stats] is what the session's targets will use; the check reads the
  /// same tests, and a mismatch is reported as a load failure.
  Future<bool> _confirmMaxPullFreshness(
    TrainingProfileEntity profile,
    MaxPullStatistics stats,
  ) async {
    final MaxPullFreshness freshness;
    try {
      final tests = await ref.read(
        maxPullTestsByDeviceProvider(profile.deviceId).future,
      );
      freshness = ref.read(maxPullFreshnessServiceProvider).evaluate(
            tests: tests,
            stats: stats,
            now: DateTime.now(),
          );
    } catch (e) {
      debugPrint('Failed to check how recent the max pull is: $e');
      await _showMaxPullLoadFailedDialog(profile);
      return false;
    }
    if (!freshness.shouldWarn) return true;
    if (!mounted) return false;

    final choice = await showDialog<MaxPullFreshnessChoice>(
      context: context,
      builder: (context) => MaxPullFreshnessDialog(
        freshness: freshness,
        deviceName: _deviceNickname(profile)!,
        loadPct: uniformWorkLoad(profile),
        isMetric: ref.read(profileControllerProvider).isMetricUnits,
      ),
    );
    if (choice == MaxPullFreshnessChoice.testFirst && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const BenchmarksPage(highlightMaxPull: true),
        ),
      );
      return false;
    }
    return choice == MaxPullFreshnessChoice.train;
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
      await _handleStartTraining(profile);
    }
  }

  /// Initialize training and show tare dialog (same pattern as structured training)
  Future<void> _initializeTrainingAndShowTare(
      TrainingProfileEntity profile) async {
    final deviceState = ref.read(deviceControllerProvider);
    final connectedDevice = deviceState.connectedDevices.isNotEmpty
        ? deviceState.connectedDevices.first
        : null;

    if (connectedDevice == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('No device connected'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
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
      }
    } catch (e) {
      debugPrint('Failed to start training: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
                'Couldn\'t start training. Check the device is on and in range.'),
            backgroundColor: Theme.of(context).colorScheme.error,
            action: SnackBarAction(
              label: 'Try again',
              textColor: Theme.of(context).colorScheme.onError,
              onPressed: () => _initializeTrainingAndShowTare(profile),
            ),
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to save profile order'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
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
                              context, AppIconSizes.extraLarge),
                          height: ResponsiveUtils.responsiveIconSize(
                              context, AppIconSizes.extraLarge),
                          decoration: const BoxDecoration(
                            color: Colors.transparent,
                          ),
                          child: Icon(
                            Icons.fitness_center,
                            color: Theme.of(context).colorScheme.primary,
                            size: ResponsiveUtils.responsiveIconSize(
                                context, AppIconSizes.large),
                          ),
                        ),
                        SizedBox(
                            width: ResponsiveUtils.responsiveSpacing(
                                context, AppSpacing.smMd)),
                        Expanded(
                          child: Text(
                            'Training',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontSize: Theme.of(context)
                                          .textTheme
                                          .headlineSmall!
                                          .fontSize! *
                                      ResponsiveUtils.responsiveFontScale(
                                          context),
                                  height: 1.0,
                                ),
                          ),
                        ),
                        SizedBox(
                            width: ResponsiveUtils.responsiveSpacing(
                                context, AppSpacing.smMd)),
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
