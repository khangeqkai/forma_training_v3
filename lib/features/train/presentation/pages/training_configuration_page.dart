import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../train_strings.dart';
import '../../domain/services/training_configuration_editor_service.dart';
import '../widgets/discard_confirmation_dialog.dart';
import '../widgets/training_configuration_form_body.dart';
import 'training_configuration_rep_actions.dart';
import '../widgets/clear_target_loads_dialog.dart';
import '../widgets/training_template_dialog.dart';
import '../../domain/entities/training_template_entity.dart';
import '../../domain/entities/set_entity.dart';
import '../controllers/training_profile_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_dialog_route.dart';

class TrainingConfigurationPage extends ConsumerStatefulWidget {
  final TrainingProfileEntity? profile; // For editing existing profile

  /// A built-in template a new workout starts from (ignored when editing).
  final TrainingTemplateEntity? template;

  const TrainingConfigurationPage({super.key, this.profile, this.template});

  @override
  ConsumerState<TrainingConfigurationPage> createState() =>
      _TrainingConfigurationPageState();
}

class _TrainingConfigurationPageState
    extends ConsumerState<TrainingConfigurationPage>
    with TrainingConfigurationRepActions {
  late final TextEditingController _nameController;
  TrainingDeviceEntity? _selectedDevice;
  late TargetPowerMode _selectedTargetPower;
  @override
  late List<SetEntity> sets;
  @override
  Set<String> selectedSetIds = {};
  @override
  Set<String> selectedRepIds = {};
  @override
  bool selecting = false;
  bool _isSaving = false;

  // What the page opened with, so leaving only asks when something changed
  late final String _initialName;
  late final TargetPowerMode _initialTargetPower;
  late final List<SetEntity> _initialSets;
  String? _initialDeviceId;

  @override
  void initState() {
    super.initState();

    // Initialize with existing profile data or defaults
    final profile = widget.profile;
    final template = profile == null ? widget.template : null;
    _nameController = TextEditingController(
      text: profile?.name ?? template?.name ?? TrainStrings.newWorkoutName,
    );
    _selectedTargetPower = profile?.targetPowerMode ?? TargetPowerMode.percentMaxPull;
    sets = profile != null
        ? List.from(profile.sets)
        : template != null
            ? editor.appendTemplateSets([], template: template)
            : [];
    _initialName = _nameController.text.trim();
    _initialTargetPower = _selectedTargetPower;
    _initialSets = List.unmodifiable(sets);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDevices();
    });
  }

  void _loadDevices() async {
    final authState = ref.read(authControllerProvider);
    if (authState.user != null) {
      await ref
          .read(trainingDeviceControllerProvider.notifier)
          .getUserDevices(authState.user!.id);
      if (!mounted) return;

      final deviceState = ref.read(trainingDeviceControllerProvider);

      if (deviceState.customDevicesError != null) {
        SnackBarService.showWarning(
          context,
          "Couldn't load your custom devices. Only the standard device is available.",
        );
      }

      // If editing, select the profile's device. If it isn't available,
      // leave it unselected so saving asks the user to pick one, rather than
      // silently moving the profile to another device.
      if (widget.profile != null) {
        final profileDevice = deviceState.devices
            .where((d) => d.id == widget.profile!.deviceId)
            .firstOrNull;
        setState(() {
          _selectedDevice = profileDevice;
          _initialDeviceId = profileDevice?.id;
        });
      } else {
        // Auto-select first device if creating new profile
        if (deviceState.devices.isNotEmpty && _selectedDevice == null) {
          setState(() {
            _selectedDevice = deviceState.devices.first;
            _initialDeviceId = _selectedDevice!.id;
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _handleAddSet() {
    setState(() {
      sets = editor.addSet(sets);
    });
  }

  @override
  bool get isPercentageMode =>
      _selectedTargetPower == TargetPowerMode.percentMaxPull ||
      _selectedTargetPower == TargetPowerMode.percentTodaysMaxPull;

  void _handleReorderSets(int oldIndex, int newIndex) {
    setState(() {
      sets = editor.reorderSets(sets, oldIndex: oldIndex, newIndex: newIndex);
    });
  }

  /// Between two % modes the targets keep their meaning. Between kg and %
  /// they don't, so the user is asked and the targets are cleared.
  Future<void> _changeTargetPower(TargetPowerMode mode) async {
    if (mode == _selectedTargetPower) return;
    final unitChanges =
        TrainingConfigurationEditorService.targetUnitChanges(_selectedTargetPower, mode);
    if (unitChanges && editor.hasTargetLoads(sets)) {
      final clear = await ClearTargetLoadsDialog.show(context,
          toPercent: mode != TargetPowerMode.manual);
      if (!clear || !mounted) return;
    }
    setState(() {
      if (unitChanges) sets = editor.clearTargetLoads(sets);
      _selectedTargetPower = mode;
    });
  }

  void _handleLoadTemplate() async {
    final template = await showGlassDialog<TrainingTemplateEntity>(
      context: context,
      builder: (BuildContext context) => const TrainingTemplateDialog(),
    );

    if (template != null && mounted) {
      // Templates are in % of max pull. Existing kg targets would be read
      // as % once the mode changes, so they are cleared first (or nothing
      // is loaded).
      final toPercent = _selectedTargetPower == TargetPowerMode.manual;
      if (toPercent && editor.hasTargetLoads(sets)) {
        final clear = await ClearTargetLoadsDialog.show(context, toPercent: true);
        if (!clear || !mounted) return;
      }
      setState(() {
        if (toPercent) {
          sets = editor.clearTargetLoads(sets);
          _selectedTargetPower = TargetPowerMode.percentMaxPull;
        }
        // Add template sets after existing user-created sets
        sets = editor.appendTemplateSets(sets, template: template);

        // Clear selection
        selectedSetIds.clear();
        selectedRepIds.clear();
      });

      // Show confirmation message
      if (mounted) {
        final workReps = sets.fold<int>(0, (sum, set) => sum + set.workRepCount);
        SnackBarService.showSuccess(
          context,
          '${template.name} template loaded: ${sets.length} sets, $workReps reps',
          duration: const Duration(seconds: 2),
        );
      }
    }
  }

  String? _validateConfiguration() {
    // Validate program name
    if (_nameController.text.trim().isEmpty) {
      return TrainStrings.workoutNameEmpty;
    }

    // Check for duplicate name (only when creating or if name changed during edit)
    final profileState = ref.read(trainingProfileControllerProvider);
    final trimmedName = _nameController.text.trim();
    final isDuplicate = profileState.profiles.any((profile) {
      // When editing, allow the same name if it's the same profile
      if (widget.profile != null && profile.id == widget.profile!.id) {
        return false;
      }
      return profile.name.toLowerCase() == trimmedName.toLowerCase();
    });

    if (isDuplicate) {
      return TrainStrings.workoutNameTaken;
    }

    // Validate device selection
    if (_selectedDevice == null) {
      return 'Please select a training device';
    }

    // Validate at least one set
    if (sets.isEmpty) {
      return 'Please add at least one set';
    }

    // Validate at least one repetition across all sets
    // Rests alone are nothing to pull: count work reps, as the editor shows
    final workReps = sets.fold<int>(0, (sum, set) => sum + set.workRepCount);
    if (workReps == 0) {
      return TrainStrings.addAtLeastOneRep;
    }

    if (editor.hasMissingTargetLoads(sets)) {
      return TrainStrings.setEveryTarget;
    }

    return null; // All validations passed
  }

  void _handleSave() async {
    // Validate before saving
    final error = _validateConfiguration();
    if (error != null) {
      SnackBarService.showError(context, error);
      return;
    }

    // Get the current user
    final authState = ref.read(authControllerProvider);
    if (authState.user == null) {
      SnackBarService.showError(context, 'User not authenticated');
      return;
    }

    // Guard against double-tap / re-entrant saves. Placed after all early
    // returns and before the first await so it can never be set without the
    // finally below resetting it.
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      // Create or update the training profile entity
      final profile = editor.buildProfile(
        existing: widget.profile,
        userId: authState.user!.id,
        name: _nameController.text.trim(),
        deviceId: _selectedDevice!.id,
        targetPowerMode: _selectedTargetPower,
        sets: sets,
      );

      // Save the profile using the controller
      if (widget.profile != null) {
        await ref.read(trainingProfileControllerProvider.notifier).updateProfile(profile);
      } else {
        await ref.read(trainingProfileControllerProvider.notifier).createProfile(profile);
      }

      // Check for errors
      final controllerState = ref.read(trainingProfileControllerProvider);
      if (controllerState.errorMessage != null && mounted) {
        SnackBarService.showError(context, controllerState.errorMessage!);
        return;
      }

      // Show success message and navigate back
      if (mounted) {
        SnackBarService.showSuccess(
          context,
          widget.profile != null
              ? TrainStrings.workoutUpdated(profile.name)
              : TrainStrings.workoutSaved(profile.name),
        );
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }


  bool _hasUnsavedChanges() =>
      _nameController.text.trim() != _initialName ||
      _selectedDevice?.id != _initialDeviceId ||
      _selectedTargetPower != _initialTargetPower ||
      !listEquals(sets, _initialSets);

  Future<bool> _showDiscardConfirmation() async {
    if (!_hasUnsavedChanges()) return true;

    final result = await showGlassDialog<bool>(
      context: context,
      builder: (BuildContext context) => const DiscardConfirmationDialog(),
    );

    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final deviceState = ref.watch(trainingDeviceControllerProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;

        final shouldPop = await _showDiscardConfirmation();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundBottom,
      body: Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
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
            TrainingConfigurationFormBody(
              nameController: _nameController,
              isEditing: widget.profile != null,
              selectedDevice: _selectedDevice,
              availableDevices: deviceState.devices,
              selectedTargetPower: _selectedTargetPower,
              sets: sets,
              selectedSetIds: selectedSetIds,
              selectedRepIds: selectedRepIds,
              selecting: selecting,
              onDeviceChanged: (device) {
                setState(() {
                  _selectedDevice = device;
                });
              },
              onTargetPowerChanged: _changeTargetPower,
              onAddSet: _handleAddSet,
              onLoadTemplate: _handleLoadTemplate,
              onStartSelecting: handleStartSelecting,
              onDoneSelecting: handleDoneSelecting,
              onSelectGroup: handleSelectGroup,
              onToggleSetSelection: handleToggleSetSelection,
              onToggleRepSelection: handleToggleRepSelection,
              onDeleteSelected: handleDeleteSelected,
              onCopySelected: handleCopySelected,
              onEditSelected: handleEditSelected,
              onAddRepToSet: handleAddRepToSet,
              onEditRepetition: handleEditRepetition,
              onDuplicateSet: handleDuplicateSet,
              onDeleteSet: handleDeleteSet,
              onReorderSets: _handleReorderSets,
            ),

            // Bottom bar with back and save buttons
            UnifiedBottomBar.backAndSave(
              onBack: () async {
                final shouldPop = await _showDiscardConfirmation();
                if (shouldPop && context.mounted) {
                  Navigator.of(context).pop();
                }
              },
              onSave: _handleSave,
              saveText: TrainStrings.saveWorkout,
              hideOnKeyboard: true,
              isSaving: _isSaving,
            ),
          ],
        ),
      ),
    ),
    );
  }

}
