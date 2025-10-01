import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../widgets/repetition_type_dialog.dart';
import '../widgets/repetition_detail_dialog.dart';

enum TargetPowerMode {
  percentMaxPull,
  manual,
  percentTodaysMaxPull,
}

class Repetition {
  final String id;
  final RepetitionType type;
  final int durationSeconds;
  final double? targetLoad; // null for rest

  Repetition({
    required this.id,
    required this.type,
    required this.durationSeconds,
    this.targetLoad,
  });
}

class TrainingConfigurationPage extends ConsumerStatefulWidget {
  const TrainingConfigurationPage({super.key});

  @override
  ConsumerState<TrainingConfigurationPage> createState() =>
      _TrainingConfigurationPageState();
}

class _TrainingConfigurationPageState
    extends ConsumerState<TrainingConfigurationPage> {
  final TextEditingController _nameController =
      TextEditingController(text: 'New Training Program');
  TrainingDeviceEntity? _selectedDevice;
  TargetPowerMode _selectedTargetPower = TargetPowerMode.percentMaxPull;
  List<Repetition> _repetitions = [];
  Set<String> _selectedRepetitionIds = {};

  @override
  void initState() {
    super.initState();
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

      // Auto-select first device if available
      final deviceState = ref.read(trainingDeviceControllerProvider);
      if (deviceState.devices.isNotEmpty && _selectedDevice == null) {
        setState(() {
          _selectedDevice = deviceState.devices.first;
        });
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

  void _handleReorderRepetitions(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final item = _repetitions.removeAt(oldIndex);
      _repetitions.insert(newIndex, item);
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
      builder: (BuildContext context) => _DeleteConfirmationDialog(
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
      builder: (BuildContext context) => const _CopyCountDialog(),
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

  String? _validateConfiguration() {
    // Validate program name
    if (_nameController.text.trim().isEmpty) {
      return 'Program name cannot be empty';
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

  void _handleSave() {
    // Validate before saving
    final error = _validateConfiguration();
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    // Debug print for testing
    print('=== Training Program Configuration ===');
    print('Name: ${_nameController.text}');
    print('Device: ${_selectedDevice?.displayString ?? "None selected"}');
    print('Target Power: ${_getTargetPowerString()}');
    print('Repetitions:');
    for (final rep in _repetitions) {
      final typeStr = _getRepetitionTypeString(rep.type);
      final durationStr = '${rep.durationSeconds}s';
      final loadStr = rep.targetLoad != null
          ? (_selectedTargetPower == TargetPowerMode.manual
              ? '${rep.targetLoad}kg'
              : '${rep.targetLoad}%')
          : 'N/A';
      print('  - $typeStr: ${durationStr}, Load: $loadStr');
    }
    print('=====================================');

    // Navigate back
    Navigator.of(context).pop();
  }

  String _getTargetPowerString() {
    switch (_selectedTargetPower) {
      case TargetPowerMode.percentMaxPull:
        return '%Max Pull';
      case TargetPowerMode.manual:
        return 'Manual';
      case TargetPowerMode.percentTodaysMaxPull:
        return '%Today\'s Max Pull';
    }
  }

  String _getRepetitionTypeString(RepetitionType type) {
    switch (type) {
      case RepetitionType.left:
        return 'Left';
      case RepetitionType.right:
        return 'Right';
      case RepetitionType.rest:
        return 'Rest';
    }
  }

  IconData _getRepetitionIcon(RepetitionType type) {
    switch (type) {
      case RepetitionType.left:
        return Icons.arrow_back;
      case RepetitionType.right:
        return Icons.arrow_forward;
      case RepetitionType.rest:
        return Icons.pause_circle_outline;
    }
  }

  String _getRepetitionSubtitle(Repetition repetition) {
    final duration = '${repetition.durationSeconds}s';

    if (repetition.targetLoad == null) {
      return duration;
    }

    final loadStr = _selectedTargetPower == TargetPowerMode.manual
        ? '${repetition.targetLoad}kg'
        : '${repetition.targetLoad}%';

    return '$duration • $loadStr';
  }

  int _calculateTotalDuration() {
    return _repetitions.fold(0, (sum, rep) => sum + rep.durationSeconds);
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;

    if (minutes == 0) {
      return '${remainingSeconds}s';
    } else if (remainingSeconds == 0) {
      return '${minutes}m';
    } else {
      return '${minutes}m ${remainingSeconds}s';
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
      builder: (BuildContext context) => _DiscardConfirmationDialog(),
    );

    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final deviceState = ref.watch(trainingDeviceControllerProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) async {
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

                      // Name Field
                      _buildFieldLabel('Program Name'),
                      SizedBox(
                          height: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.sm)),
                      TextField(
                        controller: _nameController,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: colorScheme.primary,
                            ),
                        decoration: InputDecoration(
                          hintText: 'Enter program name',
                          hintStyle: TextStyle(
                            color: colorScheme.primary.withValues(alpha: 0.4),
                          ),
                          filled: true,
                          fillColor: colorScheme.surface.withValues(alpha: 0.3),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: colorScheme.primary.withValues(alpha: 0.3),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: colorScheme.primary.withValues(alpha: 0.3),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: colorScheme.primary,
                              width: 2,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(
                          height: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.lg)),

                      // Training Device Field
                      _buildFieldLabel('Training Device'),
                      SizedBox(
                          height: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.sm)),
                      _buildDeviceDropdown(deviceState, colorScheme),

                      SizedBox(
                          height: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.lg)),

                      // Target Power Field
                      _buildFieldLabel('Target Power'),
                      SizedBox(
                          height: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.sm)),
                      _buildTargetPowerOptions(colorScheme),

                      SizedBox(
                          height: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.lg)),

                      // Repetition Matrix Field
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildFieldLabel('Repetition Matrix'),
                          if (_repetitions.isNotEmpty)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.sm),
                                vertical: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.xs),
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.primary.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${_repetitions.length} reps • ~${_formatDuration(_calculateTotalDuration())}',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: colorScheme.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ),
                        ],
                      ),
                      SizedBox(
                          height: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.sm)),

                      _buildRepetitionMatrix(colorScheme),

                      // Bottom spacing to account for the save button
                      SizedBox(height: 120),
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

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
    );
  }

  Widget _buildDeviceDropdown(
      TrainingDeviceState deviceState, ColorScheme colorScheme) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<TrainingDeviceEntity>(
          isExpanded: true,
          value: _selectedDevice,
          hint: Padding(
            padding: EdgeInsets.symmetric(
                horizontal:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            child: Text(
              'Select a device',
              style: TextStyle(
                color: colorScheme.primary.withValues(alpha: 0.4),
              ),
            ),
          ),
          dropdownColor: colorScheme.surface,
          icon: Padding(
            padding: EdgeInsets.only(
                right:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            child: Icon(Icons.arrow_drop_down, color: colorScheme.primary),
          ),
          items: deviceState.devices.map((device) {
            return DropdownMenuItem<TrainingDeviceEntity>(
              value: device,
              child: Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.md)),
                child: Text(
                  device.displayString,
                  style: TextStyle(color: colorScheme.primary),
                ),
              ),
            );
          }).toList(),
          onChanged: (TrainingDeviceEntity? newDevice) {
            setState(() {
              _selectedDevice = newDevice;
            });
          },
        ),
      ),
    );
  }

  Widget _buildTargetPowerOptions(ColorScheme colorScheme) {
    return Column(
      children: [
        _buildTargetPowerOption(
          TargetPowerMode.percentMaxPull,
          '%Max Pull',
          colorScheme,
        ),
        SizedBox(
            height:
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        _buildTargetPowerOption(
          TargetPowerMode.manual,
          'Manual',
          colorScheme,
        ),
        SizedBox(
            height:
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        _buildTargetPowerOption(
          TargetPowerMode.percentTodaysMaxPull,
          '%Today\'s Max Pull',
          colorScheme,
        ),
      ],
    );
  }

  Widget _buildTargetPowerOption(
      TargetPowerMode mode, String label, ColorScheme colorScheme) {
    final isSelected = _selectedTargetPower == mode;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedTargetPower = mode;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primary.withValues(alpha: 0.2)
              : colorScheme.surface.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.primary.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: colorScheme.primary,
            ),
            SizedBox(
                width:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRepetitionMatrix(ColorScheme colorScheme) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          // Action buttons row (select all, deselect all, delete, copy)
          if (_repetitions.isNotEmpty)
            Padding(
              padding: EdgeInsets.all(
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              child: Column(
                children: [
                  // First row: Select All and Deselect All
                  Row(
                    children: [
                      // Select All button
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _handleSelectAll,
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                              vertical: ResponsiveUtils.responsiveSpacing(
                                  context, AppSpacing.sm),
                            ),
                            side: BorderSide(
                              color: colorScheme.primary.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            'Select All',
                            style: TextStyle(
                              color: colorScheme.primary,
                              fontSize: Theme.of(context).textTheme.bodySmall?.fontSize,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(
                          width: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.sm)),

                      // Deselect All button
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _selectedRepetitionIds.isNotEmpty
                              ? _handleDeselectAll
                              : null,
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                              vertical: ResponsiveUtils.responsiveSpacing(
                                  context, AppSpacing.sm),
                            ),
                            side: BorderSide(
                              color: colorScheme.primary.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            'Deselect All',
                            style: TextStyle(
                              color: _selectedRepetitionIds.isNotEmpty
                                  ? colorScheme.primary
                                  : colorScheme.primary.withValues(alpha: 0.3),
                              fontSize: Theme.of(context).textTheme.bodySmall?.fontSize,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Second row: Delete and Copy (only show when items selected)
                  if (_selectedRepetitionIds.isNotEmpty) ...[
                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.sm)),
                    Row(
                      children: [
                        // Delete button
                        Expanded(
                          child: FilledButton(
                            onPressed: _handleDeleteSelectedRepetitions,
                            style: FilledButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                vertical: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.sm),
                              ),
                              backgroundColor: colorScheme.error,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.delete_outline,
                                  size: ResponsiveUtils.responsiveIconSize(context, 16),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Delete ${_selectedRepetitionIds.length}',
                                  style: TextStyle(
                                    fontSize: Theme.of(context).textTheme.bodySmall?.fontSize,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        SizedBox(
                            width: ResponsiveUtils.responsiveSpacing(
                                context, AppSpacing.sm)),

                        // Copy button
                        Expanded(
                          child: FilledButton(
                            onPressed: _handleCopySelectedRepetitions,
                            style: FilledButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                vertical: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.sm),
                              ),
                              backgroundColor: colorScheme.primary,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.content_copy,
                                  size: ResponsiveUtils.responsiveIconSize(context, 16),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Copy ${_selectedRepetitionIds.length}',
                                  style: TextStyle(
                                    fontSize: Theme.of(context).textTheme.bodySmall?.fontSize,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

          // Reorderable list of repetitions
          if (_repetitions.isNotEmpty)
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _repetitions.length,
              onReorder: _handleReorderRepetitions,
              proxyDecorator: (child, index, animation) {
                return AnimatedBuilder(
                  animation: animation,
                  builder: (BuildContext context, Widget? child) {
                    return Material(
                      elevation: 0,
                      color: Colors.transparent,
                      child: child,
                    );
                  },
                  child: child,
                );
              },
              itemBuilder: (context, index) {
                final repetition = _repetitions[index];
                final isSelected = _selectedRepetitionIds.contains(repetition.id);
                return _buildRepetitionRow(
                  key: ValueKey(repetition.id),
                  index: index + 1, // 1-based index for display
                  repetition: repetition,
                  colorScheme: colorScheme,
                  isSelected: isSelected,
                );
              },
            ),

          // Add button row
          _buildAddRepetitionButton(colorScheme),
        ],
      ),
    );
  }

  Widget _buildRepetitionRow({
    required Key key,
    required int index,
    required Repetition repetition,
    required ColorScheme colorScheme,
    required bool isSelected,
  }) {
    return Container(
      key: key,
      margin: EdgeInsets.only(
        left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
        right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
        top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
      ),
      padding: EdgeInsets.all(
          ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
      decoration: BoxDecoration(
        color: isSelected
            ? colorScheme.primary.withValues(alpha: 0.3)
            : colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: isSelected
            ? Border.all(
                color: colorScheme.primary,
                width: 2,
              )
            : null,
      ),
      child: Row(
        children: [
          // Index number
          Container(
            width: ResponsiveUtils.responsiveIconSize(context, 28),
            height: ResponsiveUtils.responsiveIconSize(context, 28),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              '$index',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),

          SizedBox(
              width:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

          // Checkbox with larger tap area
          GestureDetector(
            onTap: () => _handleToggleRepetitionSelection(repetition.id),
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: EdgeInsets.all(
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              child: Container(
                width: ResponsiveUtils.responsiveIconSize(context, 24),
                height: ResponsiveUtils.responsiveIconSize(context, 24),
                decoration: BoxDecoration(
                  color: isSelected
                      ? colorScheme.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: colorScheme.primary,
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? Icon(
                        Icons.check,
                        color: colorScheme.onPrimary,
                        size: ResponsiveUtils.responsiveIconSize(context, 16),
                      )
                    : null,
              ),
            ),
          ),

          SizedBox(
              width:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

          // Label with duration and load - Tappable to edit
          Expanded(
            child: GestureDetector(
              onTap: () => _handleEditRepetition(repetition),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getRepetitionSubtitle(repetition),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  SizedBox(
                      height: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.xs)),
                  Text(
                    _getRepetitionTypeString(repetition.type),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.primary.withValues(alpha: 0.7),
                        ),
                  ),
                ],
              ),
            ),
          ),

          // Edit button
          IconButton(
            icon: Icon(
              Icons.edit,
              color: colorScheme.primary,
              size: ResponsiveUtils.responsiveIconSize(context, 18),
            ),
            onPressed: () => _handleEditRepetition(repetition),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),

          SizedBox(
              width:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),

          // Delete button
          IconButton(
            icon: Icon(
              Icons.close,
              color: colorScheme.primary,
              size: ResponsiveUtils.responsiveIconSize(context, 20),
            ),
            onPressed: () => _handleDeleteRepetition(repetition.id),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildAddRepetitionButton(ColorScheme colorScheme) {
    return InkWell(
      onTap: _handleAddRepetition,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
        decoration: BoxDecoration(
          color: colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: 0.3),
            style: BorderStyle.solid,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add,
              color: colorScheme.primary,
              size: ResponsiveUtils.responsiveIconSize(context, 20),
            ),
            SizedBox(
                width:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            Text(
              'Add Repetition',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiscardConfirmationDialog extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
            child: Container(
              constraints: BoxConstraints(
                maxWidth: 450,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colorScheme.primaryContainer.withValues(alpha: 0.9),
                    colorScheme.secondary.withValues(alpha: 0.9),
                  ],
                ),
                borderRadius: BorderRadius.circular(25),
                border: GradientBoxBorder(
                  gradient: LinearGradient(
                    colors: [
                      colorScheme.primary.withValues(alpha: 0.5),
                      colorScheme.secondaryContainer.withValues(alpha: 0.5),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  width: 2,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header with Warning Icon
                    Container(
                      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.md)),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colorScheme.error.withValues(alpha: 0.2),
                            colorScheme.errorContainer.withValues(alpha: 0.2),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.warning_amber_rounded,
                        color: colorScheme.error,
                        size: ResponsiveUtils.responsiveIconSize(context, 32),
                      ),
                    ),

                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.lg)),

                    // Title
                    Text(
                      'Discard Changes?',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: colorScheme.onSurface,
                                fontWeight: FontWeight.bold,
                                fontSize: (Theme.of(context)
                                            .textTheme
                                            .headlineSmall
                                            ?.fontSize ??
                                        20) *
                                    ResponsiveUtils.responsiveFontScale(
                                        context),
                              ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.md)),

                    // Description
                    Text(
                      'You have unsaved changes. Are you sure you want to discard them?',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.8),
                            fontSize: (Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.fontSize ??
                                    14) *
                                ResponsiveUtils.responsiveFontScale(context),
                          ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.lg)),

                    // Action buttons
                    Row(
                      children: [
                        // Cancel button
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                vertical: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.md),
                              ),
                            ),
                            child: const Text('Cancel'),
                          ),
                        ),

                        SizedBox(
                            width: ResponsiveUtils.responsiveSpacing(
                                context, AppSpacing.md)),

                        // Discard button
                        Expanded(
                          child: FilledButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            style: FilledButton.styleFrom(
                              backgroundColor: colorScheme.error,
                              foregroundColor: colorScheme.onError,
                              padding: EdgeInsets.symmetric(
                                vertical: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.md),
                              ),
                            ),
                            child: const Text('Discard'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DeleteConfirmationDialog extends StatelessWidget {
  final int count;

  const _DeleteConfirmationDialog({required this.count});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 450),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colorScheme.primaryContainer.withValues(alpha: 0.9),
                    colorScheme.secondary.withValues(alpha: 0.9),
                  ],
                ),
                borderRadius: BorderRadius.circular(25),
                border: GradientBoxBorder(
                  gradient: LinearGradient(
                    colors: [
                      colorScheme.primary.withValues(alpha: 0.5),
                      colorScheme.secondaryContainer.withValues(alpha: 0.5),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  width: 2,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header with Warning Icon
                    Container(
                      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.md)),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colorScheme.error.withValues(alpha: 0.2),
                            colorScheme.errorContainer.withValues(alpha: 0.2),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.delete_outline,
                        color: colorScheme.error,
                        size: ResponsiveUtils.responsiveIconSize(context, 32),
                      ),
                    ),

                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.lg)),

                    // Title
                    Text(
                      'Delete $count Repetitions?',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: colorScheme.onSurface,
                                fontWeight: FontWeight.bold,
                                fontSize: (Theme.of(context)
                                            .textTheme
                                            .headlineSmall
                                            ?.fontSize ??
                                        20) *
                                    ResponsiveUtils.responsiveFontScale(
                                        context),
                              ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.md)),

                    // Description
                    Text(
                      'Are you sure you want to delete the selected repetitions? This action cannot be undone.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.8),
                            fontSize: (Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.fontSize ??
                                    14) *
                                ResponsiveUtils.responsiveFontScale(context),
                          ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.lg)),

                    // Action buttons
                    Row(
                      children: [
                        // Cancel button
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                vertical: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.md),
                              ),
                            ),
                            child: const Text('Cancel'),
                          ),
                        ),

                        SizedBox(
                            width: ResponsiveUtils.responsiveSpacing(
                                context, AppSpacing.md)),

                        // Delete button
                        Expanded(
                          child: FilledButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            style: FilledButton.styleFrom(
                              backgroundColor: colorScheme.error,
                              foregroundColor: colorScheme.onError,
                              padding: EdgeInsets.symmetric(
                                vertical: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.md),
                              ),
                            ),
                            child: const Text('Delete'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CopyCountDialog extends StatefulWidget {
  const _CopyCountDialog();

  @override
  State<_CopyCountDialog> createState() => _CopyCountDialogState();
}

class _CopyCountDialogState extends State<_CopyCountDialog> {
  late FixedExtentScrollController _countController;
  int _currentCount = 1;

  @override
  void initState() {
    super.initState();
    _countController = FixedExtentScrollController(initialItem: 0);
  }

  @override
  void dispose() {
    _countController.dispose();
    super.dispose();
  }

  void _handleSave() {
    Navigator.of(context).pop(_currentCount);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final bottomPadding = mediaQuery.padding.bottom;
    final topPadding = mediaQuery.padding.top;

    // Calculate modal height dynamically
    final maxModalHeight = screenHeight - topPadding - bottomPadding - 40;
    final modalHeight = (430 + bottomPadding).clamp(350.0, maxModalHeight);

    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: bottomPadding + ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
            child: Container(
              height: modalHeight,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colorScheme.surface.withValues(alpha: 0.5),
                    colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  ],
                ),
                borderRadius: BorderRadius.circular(25),
                border: GradientBoxBorder(
                  gradient: LinearGradient(
                    colors: [
                      colorScheme.primary,
                      colorScheme.secondaryContainer,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  // Header with title
                  Container(
                    height: ResponsiveUtils.responsiveSpacing(context, 60),
                    padding: EdgeInsets.only(
                      top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                      left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                      right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                    ),
                    child: Text(
                      'How many copies?',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                            fontSize: (Theme.of(context).textTheme.titleLarge?.fontSize ?? 20) *
                                ResponsiveUtils.responsiveFontScale(context),
                          ),
                    ),
                  ),
                  // Picker
                  Expanded(
                    child: CupertinoPicker(
                      scrollController: _countController,
                      itemExtent: 44,
                      onSelectedItemChanged: (index) {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _currentCount = index + 1;
                        });
                      },
                      children: List.generate(
                        20, // 1-20 copies
                        (index) {
                          return Center(
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(color: colorScheme.onSurface),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  // Continue button
                  Container(
                    height: ResponsiveUtils.responsiveSpacing(context, 60),
                    padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                      vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: _handleSave,
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Text(
                          'continue',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: colorScheme.onSurface,
                                fontWeight: FontWeight.bold,
                                fontSize: (Theme.of(context).textTheme.titleMedium?.fontSize ?? 15) *
                                    ResponsiveUtils.responsiveFontScale(context),
                              ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
