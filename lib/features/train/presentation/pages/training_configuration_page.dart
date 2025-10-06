import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../widgets/repetition_type_dialog.dart';
import '../widgets/repetition_detail_dialog.dart';
import '../widgets/discard_confirmation_dialog.dart';
import '../widgets/delete_repetitions_dialog.dart';
import '../widgets/copy_count_dialog.dart';
import '../widgets/training_form_fields_widget.dart';
import '../widgets/repetition_matrix_widget.dart';
import '../widgets/training_template_dialog.dart';
import '../../domain/entities/training_template_entity.dart';
import '../../domain/entities/set_entity.dart';
import '../controllers/training_profile_controller.dart';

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

      final deviceState = ref.read(trainingDeviceControllerProvider);

      // If editing, select the profile's device
      if (widget.profile != null) {
        final profileDevice = deviceState.devices
            .where((d) => d.id == widget.profile!.deviceId)
            .firstOrNull;
        setState(() {
          _selectedDevice = profileDevice ?? deviceState.devices.firstOrNull;
        });
      } else {
        // Auto-select first device if creating new profile
        if (deviceState.devices.isNotEmpty && _selectedDevice == null) {
          setState(() {
            _selectedDevice = deviceState.devices.first;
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
      _sets.add(SetEntity(
        id: const Uuid().v4(),
        name: null, // Auto-generated name
        repetitions: [],
        orderIndex: _sets.length,
      ));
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
        final setIndex = _sets.indexWhere((s) => s.id == setId);
        if (setIndex != -1) {
          final set = _sets[setIndex];
          final updatedReps = List<RepetitionEntity>.from(set.repetitions)
            ..add(Repetition(
              id: const Uuid().v4(),
              type: repetitionType,
              durationSeconds: details.durationSeconds,
              targetLoad: details.targetLoad,
            ));
          _sets[setIndex] = set.copyWith(repetitions: updatedReps);
        }
      });
    }
  }

  void _handleDeleteRepetition(String repId) {
    setState(() {
      for (int i = 0; i < _sets.length; i++) {
        final set = _sets[i];
        final updatedReps = set.repetitions.where((r) => r.id != repId).toList();
        if (updatedReps.length != set.repetitions.length) {
          _sets[i] = set.copyWith(repetitions: updatedReps);
          _selectedRepIds.remove(repId);
          break;
        }
      }
    });
  }

  void _handleToggleSetSelection(String setId) {
    setState(() {
      if (_selectedSetIds.contains(setId)) {
        // Deselect set and all its reps
        _selectedSetIds.remove(setId);
        final set = _sets.firstWhere((s) => s.id == setId);
        for (final rep in set.repetitions) {
          _selectedRepIds.remove(rep.id);
        }
      } else {
        // Select set and all its reps
        _selectedSetIds.add(setId);
        final set = _sets.firstWhere((s) => s.id == setId);
        for (final rep in set.repetitions) {
          _selectedRepIds.add(rep.id);
        }
      }
    });
  }

  void _handleToggleRepSelection(String repId) {
    setState(() {
      if (_selectedRepIds.contains(repId)) {
        _selectedRepIds.remove(repId);
        // Also deselect the set if this rep was part of a selected set
        for (final set in _sets) {
          if (set.repetitions.any((r) => r.id == repId)) {
            _selectedSetIds.remove(set.id);
            break;
          }
        }
      } else {
        _selectedRepIds.add(repId);
      }
    });
  }

  void _handleSelectAll() {
    setState(() {
      _selectedSetIds = _sets.map((s) => s.id).toSet();
      _selectedRepIds = _sets.expand((s) => s.repetitions).map((r) => r.id).toSet();
    });
  }

  void _handleDeselectAll() {
    setState(() {
      _selectedSetIds.clear();
      _selectedRepIds.clear();
    });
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
        // Delete selected sets
        _sets.removeWhere((set) => _selectedSetIds.contains(set.id));

        // Delete selected reps from remaining sets
        for (int i = 0; i < _sets.length; i++) {
          final set = _sets[i];
          final updatedReps = set.repetitions.where((r) => !_selectedRepIds.contains(r.id)).toList();
          if (updatedReps.length != set.repetitions.length) {
            _sets[i] = set.copyWith(repetitions: updatedReps);
          }
        }

        _selectedSetIds.clear();
        _selectedRepIds.clear();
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
        // If sets are selected, copy entire sets
        if (_selectedSetIds.isNotEmpty) {
          for (int i = 0; i < copyCount; i++) {
            for (final setId in _selectedSetIds) {
              final set = _sets.firstWhere((s) => s.id == setId);
              // Only copy selected reps if any are selected, otherwise copy all
              final repsToCopy = _selectedRepIds.isEmpty
                  ? set.repetitions
                  : set.repetitions.where((r) => _selectedRepIds.contains(r.id)).toList();

              _sets.add(SetEntity(
                id: const Uuid().v4(),
                name: set.name,
                repetitions: repsToCopy.map((r) => Repetition(
                  id: const Uuid().v4(),
                  type: r.type,
                  durationSeconds: r.durationSeconds,
                  targetLoad: r.targetLoad,
                )).toList(),
                orderIndex: _sets.length,
              ));
            }
          }
        } else {
          // Only reps selected, copy within their parent sets
          for (int i = 0; i < copyCount; i++) {
            for (int setIdx = 0; setIdx < _sets.length; setIdx++) {
              final set = _sets[setIdx];
              final selectedRepsInSet = set.repetitions.where((r) => _selectedRepIds.contains(r.id)).toList();

              if (selectedRepsInSet.isNotEmpty) {
                final updatedReps = List<RepetitionEntity>.from(set.repetitions);
                for (final rep in selectedRepsInSet) {
                  updatedReps.add(Repetition(
                    id: const Uuid().v4(),
                    type: rep.type,
                    durationSeconds: rep.durationSeconds,
                    targetLoad: rep.targetLoad,
                  ));
                }
                _sets[setIdx] = set.copyWith(repetitions: updatedReps);
              }
            }
          }
        }

        _selectedSetIds.clear();
        _selectedRepIds.clear();
      });
    }
  }

  void _handleDuplicateSet(String setId) {
    setState(() {
      final set = _sets.firstWhere((s) => s.id == setId);
      _sets.add(SetEntity(
        id: const Uuid().v4(),
        name: set.name,
        repetitions: set.repetitions.map((r) => Repetition(
          id: const Uuid().v4(),
          type: r.type,
          durationSeconds: r.durationSeconds,
          targetLoad: r.targetLoad,
        )).toList(),
        orderIndex: _sets.length,
      ));
    });
  }

  void _handleDeleteSet(String setId) {
    setState(() {
      _sets.removeWhere((s) => s.id == setId);
      _selectedSetIds.remove(setId);
    });
  }

  void _handleUpdateSetName(String setId, String? name) {
    setState(() {
      final index = _sets.indexWhere((s) => s.id == setId);
      if (index != -1) {
        _sets[index] = _sets[index].copyWith(name: name);
      }
    });
  }

  void _handleReorderSets(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final set = _sets.removeAt(oldIndex);
      _sets.insert(newIndex, set);

      // Update order indices
      for (int i = 0; i < _sets.length; i++) {
        _sets[i] = _sets[i].copyWith(orderIndex: i);
      }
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
        for (int setIdx = 0; setIdx < _sets.length; setIdx++) {
          final set = _sets[setIdx];
          final repIndex = set.repetitions.indexWhere((r) => r.id == repetition.id);
          if (repIndex != -1) {
            final updatedReps = List<RepetitionEntity>.from(set.repetitions);
            updatedReps[repIndex] = Repetition(
              id: repetition.id, // Keep same ID
              type: repetition.type, // Keep same type
              durationSeconds: details.durationSeconds,
              targetLoad: details.targetLoad,
            );
            _sets[setIdx] = set.copyWith(repetitions: updatedReps);
            break;
          }
        }
      });
    }
  }

  void _handleLoadTemplate() async {
    final template = await showDialog<TrainingTemplateEntity>(
      context: context,
      builder: (BuildContext context) => const TrainingTemplateDialog(),
    );

    if (template != null && mounted) {
      setState(() {
        // Generate sets from template and add after existing sets
        final templateSets = template.generateSets();
        final startingIndex = _sets.length;

        // Update order indices and clear names (for auto-generation) for template sets
        final updatedTemplateSets = templateSets.asMap().entries.map((entry) {
          return entry.value.copyWith(
            orderIndex: startingIndex + entry.key,
            name: null, // Clear hardcoded name to allow auto-generation
          );
        }).toList();

        // Add template sets after existing user-created sets
        _sets.addAll(updatedTemplateSets);

        // Clear selection
        _selectedSetIds.clear();
        _selectedRepIds.clear();
        // Set target power to percentage mode (templates use percentages)
        _selectedTargetPower = TargetPowerMode.percentMaxPull;
      });

      // Show confirmation message
      if (mounted) {
        final totalReps = _sets.fold<int>(0, (sum, set) => sum + set.repetitionCount);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${template.name} template loaded: ${_sets.length} sets, $totalReps repetitions',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
            backgroundColor: Theme.of(context).colorScheme.surface,
            duration: const Duration(seconds: 2),
          ),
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

    // Create or update the training profile entity
    final profile = widget.profile != null
        ? widget.profile!.copyWith(
            name: _nameController.text.trim(),
            deviceId: _selectedDevice!.id,
            targetPowerMode: _selectedTargetPower,
            sets: _sets,
            updatedAt: DateTime.now(),
          )
        : TrainingProfileEntity(
            id: const Uuid().v4(),
            userId: authState.user!.id,
            name: _nameController.text.trim(),
            deviceId: _selectedDevice!.id,
            targetPowerMode: _selectedTargetPower,
            sets: _sets,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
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
  }


  bool _hasUnsavedChanges() {
    // Check if there are any changes from default state
    if (_nameController.text.trim() != 'New Training Program') return true;
    if (_selectedDevice != null) return true;
    if (_sets.isNotEmpty) return true;
    return false;
  }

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
    final colorScheme = Theme.of(context).colorScheme;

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
        backgroundColor: colorScheme.secondary,
      body: Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colorScheme.primaryContainer,
              colorScheme.secondary,
            ],
          ),
        ),
        child: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.pageContent),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                          height: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.pageContent)),

                      // Title
                      Text(
                        'Training Configuration',
                        style:
                            Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  color: colorScheme.primary,
                                  fontSize: Theme.of(context)
                                          .textTheme
                                          .headlineMedium!
                                          .fontSize! *
                                      ResponsiveUtils.responsiveFontScale(context),
                                ),
                      ),

                      SizedBox(
                          height: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.xl)),

                      // Form fields widget
                      TrainingFormFieldsWidget(
                        nameController: _nameController,
                        selectedDevice: _selectedDevice,
                        availableDevices: deviceState.devices,
                        selectedTargetPower: _selectedTargetPower,
                        repetitionCount: _sets.fold<int>(0, (sum, set) => sum + set.repetitionCount),
                        totalDurationSeconds: _sets.fold<int>(0, (sum, set) => sum + set.totalDurationSeconds),
                        onDeviceChanged: (device) {
                          setState(() {
                            _selectedDevice = device;
                          });
                        },
                        onTargetPowerChanged: (mode) {
                          setState(() {
                            _selectedTargetPower = mode;
                          });
                        },
                      ),

                      // Repetition matrix widget (now with sets)
                      RepetitionMatrixWidget(
                        sets: _sets,
                        selectedSetIds: _selectedSetIds,
                        selectedRepIds: _selectedRepIds,
                        targetPowerMode: _selectedTargetPower,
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

                      // Bottom spacing to account for the save button
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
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
            ),
          ],
        ),
      ),
    ),
    );
  }

}
