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
import '../../domain/services/repetition_format_service.dart';
import '../widgets/repetition_type_dialog.dart';
import '../widgets/repetition_detail_dialog.dart';
import '../widgets/discard_confirmation_dialog.dart';
import '../widgets/delete_repetitions_dialog.dart';
import '../widgets/copy_count_dialog.dart';
import '../widgets/training_form_fields_widget.dart';
import '../widgets/repetition_matrix_widget.dart';
import '../widgets/training_template_dialog.dart';
import '../../domain/entities/training_template_entity.dart';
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
  late List<Repetition> _repetitions;
  Set<String> _selectedRepetitionIds = {};

  @override
  void initState() {
    super.initState();

    // Initialize with existing profile data or defaults
    final profile = widget.profile;
    _nameController = TextEditingController(
      text: profile?.name ?? 'New Training Program'
    );
    _selectedTargetPower = profile?.targetPowerMode ?? TargetPowerMode.percentMaxPull;
    _repetitions = profile != null ? List.from(profile.repetitions) : [];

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

  void _handleAddRepetition() async {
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
        _repetitions.add(Repetition(
          id: const Uuid().v4(),
          type: repetitionType,
          durationSeconds: details.durationSeconds,
          targetLoad: details.targetLoad,
        ));
      });
    }
  }

  void _handleDeleteRepetition(String id) {
    setState(() {
      _repetitions.removeWhere((rep) => rep.id == id);
      _selectedRepetitionIds.remove(id);
    });
  }

  void _handleToggleRepetitionSelection(String id) {
    setState(() {
      if (_selectedRepetitionIds.contains(id)) {
        _selectedRepetitionIds.remove(id);
      } else {
        _selectedRepetitionIds.add(id);
      }
    });
  }

  void _handleSelectAll() {
    setState(() {
      _selectedRepetitionIds = _repetitions.map((r) => r.id).toSet();
    });
  }

  void _handleDeselectAll() {
    setState(() {
      _selectedRepetitionIds.clear();
    });
  }

  void _handleDeleteSelectedRepetitions() async {
    if (_selectedRepetitionIds.isEmpty) return;

    final confirm = await showDialog<bool>(
      context: context,
      barrierColor: Colors.transparent,
      builder: (BuildContext context) => DeleteRepetitionsDialog(
        count: _selectedRepetitionIds.length,
      ),
    );

    if (confirm == true && mounted) {
      setState(() {
        _repetitions.removeWhere((rep) => _selectedRepetitionIds.contains(rep.id));
        _selectedRepetitionIds.clear();
      });
    }
  }

  void _handleCopySelectedRepetitions() async {
    if (_selectedRepetitionIds.isEmpty) return;

    final copyCount = await showCupertinoModalPopup<int>(
      context: context,
      builder: (BuildContext context) => const CopyCountDialog(),
    );

    if (copyCount != null && copyCount > 0 && mounted) {
      setState(() {
        final repetitionsToCopy = _repetitions
            .where((rep) => _selectedRepetitionIds.contains(rep.id))
            .toList();

        // Copy the selected repetitions 'copyCount' times
        for (int i = 0; i < copyCount; i++) {
          for (final rep in repetitionsToCopy) {
            _repetitions.add(Repetition(
              id: const Uuid().v4(),
              type: rep.type,
              durationSeconds: rep.durationSeconds,
              targetLoad: rep.targetLoad,
            ));
          }
        }

        // Clear selection after copying since user specified exact count
        _selectedRepetitionIds.clear();
      });
    }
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
        final index = _repetitions.indexWhere((r) => r.id == repetition.id);
        if (index != -1) {
          _repetitions[index] = Repetition(
            id: repetition.id, // Keep same ID
            type: repetition.type, // Keep same type
            durationSeconds: details.durationSeconds,
            targetLoad: details.targetLoad,
          );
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
        // Replace all repetitions with template repetitions
        _repetitions = template.generateRepetitions();
        // Clear selection
        _selectedRepetitionIds.clear();
        // Set target power to percentage mode (templates use percentages)
        _selectedTargetPower = TargetPowerMode.percentMaxPull;
      });

      // Show confirmation message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${template.name} template loaded: ${_repetitions.length} repetitions',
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

    // Validate at least one repetition
    if (_repetitions.isEmpty) {
      return 'Please add at least one repetition';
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
            repetitions: _repetitions,
            updatedAt: DateTime.now(),
          )
        : TrainingProfileEntity(
            id: const Uuid().v4(),
            userId: authState.user!.id,
            name: _nameController.text.trim(),
            deviceId: _selectedDevice!.id,
            targetPowerMode: _selectedTargetPower,
            repetitions: _repetitions,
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
    if (_repetitions.isNotEmpty) return true;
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
                        repetitionCount: _repetitions.length,
                        totalDurationSeconds: RepetitionFormatService.calculateTotalDuration(_repetitions),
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

                      // Repetition matrix widget
                      RepetitionMatrixWidget(
                        repetitions: _repetitions,
                        selectedIds: _selectedRepetitionIds,
                        targetPowerMode: _selectedTargetPower,
                        onAddRepetition: _handleAddRepetition,
                        onLoadTemplate: _handleLoadTemplate,
                        onToggleSelection: _handleToggleRepetitionSelection,
                        onSelectAll: _handleSelectAll,
                        onDeselectAll: _handleDeselectAll,
                        onDeleteSelected: _handleDeleteSelectedRepetitions,
                        onCopySelected: _handleCopySelectedRepetitions,
                        onEditRepetition: _handleEditRepetition,
                        onDeleteRepetition: _handleDeleteRepetition,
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
