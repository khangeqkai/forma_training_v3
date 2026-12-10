import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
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
import '../widgets/repetition_type_dialog.dart';
import '../widgets/repetition_detail_dialog.dart';
import '../widgets/discard_confirmation_dialog.dart';
import '../widgets/delete_repetitions_dialog.dart';
import '../widgets/copy_count_dialog.dart';
import '../widgets/training_configuration_form_body.dart';
import '../widgets/clear_target_loads_dialog.dart';
import '../widgets/training_template_dialog.dart';
import '../../domain/entities/training_template_entity.dart';
import '../../domain/entities/set_entity.dart';
import '../controllers/training_profile_controller.dart';
import '../../../../core/theme/app_theme.dart';

class TrainingConfigurationPage extends ConsumerStatefulWidget {
  final TrainingProfileEntity? profile; // For editing existing profile

  const TrainingConfigurationPage({super.key, this.profile});

  @override
  ConsumerState<TrainingConfigurationPage> createState() =>
      _TrainingConfigurationPageState();
}

class _TrainingConfigurationPageState
    extends ConsumerState<TrainingConfigurationPage> {
  late final TextEditingController _nameController;
  TrainingDeviceEntity? _selectedDevice;
  late TargetPowerMode _selectedTargetPower;
  late List<SetEntity> _sets;
  Set<String> _selectedSetIds = {};
  Set<String> _selectedRepIds = {};
  bool _isSaving = false;

  // What the page opened with, so leaving only asks when something changed
  late final String _initialName;
  late final TargetPowerMode _initialTargetPower;
  late final List<SetEntity> _initialSets;
  String? _initialDeviceId;

  static const TrainingConfigurationEditorService _editor =
      TrainingConfigurationEditorService();

  @override
  void initState() {
    super.initState();

    // Initialize with existing profile data or defaults
    final profile = widget.profile;
    _nameController = TextEditingController(
      text: profile?.name ?? 'New Training Program'
    );
    _selectedTargetPower = profile?.targetPowerMode ?? TargetPowerMode.percentMaxPull;
    _sets = profile != null ? List.from(profile.sets) : [];
    _initialName = _nameController.text.trim();
    _initialTargetPower = _selectedTargetPower;
    _initialSets = List.unmodifiable(_sets);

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
      _sets = _editor.addSet(_sets);
    });
  }

  void _handleAddRepToSet(String setId) async {
    // Step 1: Ask for repetition type
    final repetitionType = await showCupertinoModalPopup<RepetitionType>(
      context: context,
      builder: (BuildContext context) => const RepetitionTypeDialog(),
    );

    if (repetitionType == null) return;

    // Step 2: Ask for details (duration and target load)
    final isPercentageMode = _selectedTargetPower == TargetPowerMode.percentMaxPull ||
        _selectedTargetPower == TargetPowerMode.percentTodaysMaxPull;

    final targetLoadLabel = isPercentageMode
        ? 'Target Load (%)'
        : 'Target Load (kg)';

    if (!mounted) return;

    final details = await showCupertinoModalPopup<RepetitionDetails>(
      context: context,
      builder: (BuildContext context) => RepetitionDetailDialog(
        type: repetitionType,
        isPercentageMode: isPercentageMode,
        targetLoadLabel: targetLoadLabel,
      ),
    );

    if (details != null && mounted) {
      setState(() {
        _sets = _editor.addRepetitionToSet(
          _sets,
          setId: setId,
          type: repetitionType,
          durationSeconds: details.durationSeconds,
          targetLoad: details.targetLoad,
        );
      });
    }
  }

  void _handleDeleteRepetition(String repId) {
    setState(() {
      _applyEditorState(_editor.deleteRepetition(
        _sets,
        repId: repId,
        selectedSetIds: _selectedSetIds,
        selectedRepIds: _selectedRepIds,
      ));
    });
  }

  void _handleToggleSetSelection(String setId) {
    setState(() {
      _applyEditorState(_editor.toggleSetSelection(
        _sets,
        setId: setId,
        selectedSetIds: _selectedSetIds,
        selectedRepIds: _selectedRepIds,
      ));
    });
  }

  void _handleToggleRepSelection(String repId) {
    setState(() {
      _applyEditorState(_editor.toggleRepSelection(
        _sets,
        repId: repId,
        selectedSetIds: _selectedSetIds,
        selectedRepIds: _selectedRepIds,
      ));
    });
  }

  void _handleSelectAll() {
    setState(() {
      _applyEditorState(_editor.selectAll(_sets));
    });
  }

  void _handleDeselectAll() {
    setState(() {
      _applyEditorState(_editor.deselectAll(_sets));
    });
  }

  /// Apply an [EditorState] result to local state. Selection sets are copied so
  /// the page retains its own mutable instances.
  void _applyEditorState(EditorState state) {
    _sets = state.sets;
    _selectedSetIds = Set<String>.from(state.selectedSetIds);
    _selectedRepIds = Set<String>.from(state.selectedRepIds);
  }

  void _handleDeleteSelected() async {
    if (_selectedSetIds.isEmpty && _selectedRepIds.isEmpty) return;

    final totalCount = _selectedSetIds.length + _selectedRepIds.length;
    final confirm = await showDialog<bool>(
      context: context,
      barrierColor: Colors.transparent,
      builder: (BuildContext context) => DeleteRepetitionsDialog(
        count: totalCount,
      ),
    );

    if (confirm == true && mounted) {
      setState(() {
        _applyEditorState(_editor.deleteSelected(
          _sets,
          selectedSetIds: _selectedSetIds,
          selectedRepIds: _selectedRepIds,
        ));
      });
    }
  }

  void _handleCopySelected() async {
    if (_selectedSetIds.isEmpty && _selectedRepIds.isEmpty) return;

    final copyCount = await showCupertinoModalPopup<int>(
      context: context,
      builder: (BuildContext context) => const CopyCountDialog(),
    );

    if (copyCount != null && copyCount > 0 && mounted) {
      setState(() {
        _applyEditorState(_editor.copySelected(
          _sets,
          copyCount: copyCount,
          selectedSetIds: _selectedSetIds,
          selectedRepIds: _selectedRepIds,
        ));
      });
    }
  }

  void _handleDuplicateSet(String setId) {
    setState(() {
      _sets = _editor.duplicateSet(_sets, setId: setId);
    });
  }

  void _handleDeleteSet(String setId) {
    setState(() {
      _applyEditorState(_editor.deleteSet(
        _sets,
        setId: setId,
        selectedSetIds: _selectedSetIds,
        selectedRepIds: _selectedRepIds,
      ));
    });
  }

  void _handleUpdateSetName(String setId, String? name) {
    setState(() {
      _sets = _editor.updateSetName(_sets, setId: setId, name: name);
    });
  }

  void _handleReorderSets(int oldIndex, int newIndex) {
    setState(() {
      _sets = _editor.reorderSets(_sets, oldIndex: oldIndex, newIndex: newIndex);
    });
  }

  void _handleEditRepetition(Repetition repetition) async {
    // Show the detail dialog pre-filled with existing values
    final isPercentageMode = _selectedTargetPower == TargetPowerMode.percentMaxPull ||
        _selectedTargetPower == TargetPowerMode.percentTodaysMaxPull;

    final targetLoadLabel = isPercentageMode
        ? 'Target Load (%)'
        : 'Target Load (kg)';

    final details = await showCupertinoModalPopup<RepetitionDetails>(
      context: context,
      builder: (BuildContext context) => RepetitionDetailDialog(
        type: repetition.type,
        isPercentageMode: isPercentageMode,
        targetLoadLabel: targetLoadLabel,
        initialDuration: repetition.durationSeconds,
        initialTargetLoad: repetition.targetLoad,
      ),
    );

    if (details != null && mounted) {
      setState(() {
        _sets = _editor.editRepetition(
          _sets,
          repetition: repetition,
          durationSeconds: details.durationSeconds,
          targetLoad: details.targetLoad,
        );
      });
    }
  }

  /// Between two % modes the targets keep their meaning. Between kg and %
  /// they don't, so the user is asked and the targets are cleared.
  Future<void> _changeTargetPower(TargetPowerMode mode) async {
    if (mode == _selectedTargetPower) return;
    final unitChanges =
        TrainingConfigurationEditorService.targetUnitChanges(_selectedTargetPower, mode);
    if (unitChanges && _editor.hasTargetLoads(_sets)) {
      final clear = await ClearTargetLoadsDialog.show(context,
          toPercent: mode != TargetPowerMode.manual);
      if (!clear || !mounted) return;
    }
    setState(() {
      if (unitChanges) _sets = _editor.clearTargetLoads(_sets);
      _selectedTargetPower = mode;
    });
  }

  void _handleLoadTemplate() async {
    final template = await showDialog<TrainingTemplateEntity>(
      context: context,
      builder: (BuildContext context) => const TrainingTemplateDialog(),
    );

    if (template != null && mounted) {
      // Templates are in % of max pull. Existing kg targets would be read
      // as % once the mode changes, so they are cleared first (or nothing
      // is loaded).
      final toPercent = _selectedTargetPower == TargetPowerMode.manual;
      if (toPercent && _editor.hasTargetLoads(_sets)) {
        final clear = await ClearTargetLoadsDialog.show(context, toPercent: true);
        if (!clear || !mounted) return;
      }
      setState(() {
        if (toPercent) {
          _sets = _editor.clearTargetLoads(_sets);
          _selectedTargetPower = TargetPowerMode.percentMaxPull;
        }
        // Add template sets after existing user-created sets
        _sets = _editor.appendTemplateSets(_sets, template: template);

        // Clear selection
        _selectedSetIds.clear();
        _selectedRepIds.clear();
      });

      // Show confirmation message
      if (mounted) {
        final totalReps = _sets.fold<int>(0, (sum, set) => sum + set.repetitionCount);
        SnackBarService.showSuccess(
          context,
          '${template.name} template loaded: ${_sets.length} sets, $totalReps repetitions',
          duration: const Duration(seconds: 2),
        );
      }
    }
  }

  String? _validateConfiguration() {
    // Validate program name
    if (_nameController.text.trim().isEmpty) {
      return 'Program name cannot be empty';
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
      return 'A program with this name already exists. Please choose a different name.';
    }

    // Validate device selection
    if (_selectedDevice == null) {
      return 'Please select a training device';
    }

    // Validate at least one set
    if (_sets.isEmpty) {
      return 'Please add at least one set';
    }

    // Validate at least one repetition across all sets
    final totalReps = _sets.fold<int>(0, (sum, set) => sum + set.repetitionCount);
    if (totalReps == 0) {
      return 'Please add at least one repetition to your sets';
    }

    if (_editor.hasMissingTargetLoads(_sets)) {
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
      final profile = _editor.buildProfile(
        existing: widget.profile,
        userId: authState.user!.id,
        name: _nameController.text.trim(),
        deviceId: _selectedDevice!.id,
        targetPowerMode: _selectedTargetPower,
        sets: _sets,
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
              ? 'Training program "${profile.name}" updated successfully'
              : 'Training program "${profile.name}" saved successfully',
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
      !listEquals(_sets, _initialSets);

  Future<bool> _showDiscardConfirmation() async {
    if (!_hasUnsavedChanges()) return true;

    final result = await showDialog<bool>(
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
              selectedDevice: _selectedDevice,
              availableDevices: deviceState.devices,
              selectedTargetPower: _selectedTargetPower,
              sets: _sets,
              selectedSetIds: _selectedSetIds,
              selectedRepIds: _selectedRepIds,
              onDeviceChanged: (device) {
                setState(() {
                  _selectedDevice = device;
                });
              },
              onTargetPowerChanged: _changeTargetPower,
              onAddSet: _handleAddSet,
              onLoadTemplate: _handleLoadTemplate,
              onToggleSetSelection: _handleToggleSetSelection,
              onToggleRepSelection: _handleToggleRepSelection,
              onSelectAll: _handleSelectAll,
              onDeselectAll: _handleDeselectAll,
              onDeleteSelected: _handleDeleteSelected,
              onCopySelected: _handleCopySelected,
              onAddRepToSet: _handleAddRepToSet,
              onEditRepetition: _handleEditRepetition,
              onDeleteRepetition: _handleDeleteRepetition,
              onDuplicateSet: _handleDuplicateSet,
              onDeleteSet: _handleDeleteSet,
              onUpdateSetName: _handleUpdateSetName,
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
              saveText: 'Save Program',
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
