import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/entities/set_entity.dart';
import 'training_form_fields_widget.dart';
import 'repetition_matrix_widget.dart';
import '../train_strings.dart';

/// Scrollable body of the training configuration page: the title, the form
/// fields (name / device / target power) and the set & repetition matrix.
///
/// Pure presentation — all state arrives via constructor params and every
/// mutation is surfaced through callbacks handled by the page.
class TrainingConfigurationFormBody extends StatelessWidget {
  /// Space under the form so the bottom save button never covers content.
  static const double _saveButtonClearance = 120;

  final TextEditingController nameController;

  /// Editing a saved workout (the title says so) rather than making one.
  final bool isEditing;
  final TrainingDeviceEntity? selectedDevice;
  final List<TrainingDeviceEntity> availableDevices;
  final TargetPowerMode selectedTargetPower;
  final List<SetEntity> sets;
  final Set<String> selectedSetIds;
  final Set<String> selectedRepIds;
  final bool selecting;

  final ValueChanged<TrainingDeviceEntity?> onDeviceChanged;
  final ValueChanged<TargetPowerMode> onTargetPowerChanged;
  final VoidCallback onAddSet;
  final VoidCallback onLoadTemplate;
  final ValueChanged<String> onToggleSetSelection;
  final ValueChanged<String> onToggleRepSelection;
  final VoidCallback onStartSelecting;
  final VoidCallback onDoneSelecting;
  final ValueChanged<Set<String>> onSelectGroup;
  final VoidCallback onEditSelected;
  final VoidCallback onDeleteSelected;
  final VoidCallback onCopySelected;
  final ValueChanged<String> onAddRepToSet;
  final ValueChanged<Repetition> onEditRepetition;
  final ValueChanged<String> onDeleteRepetition;
  final ValueChanged<String> onDuplicateSet;
  final ValueChanged<String> onDeleteSet;
  final void Function(int oldIndex, int newIndex) onReorderSets;

  const TrainingConfigurationFormBody({
    super.key,
    required this.nameController,
    required this.isEditing,
    required this.selectedDevice,
    required this.availableDevices,
    required this.selectedTargetPower,
    required this.sets,
    required this.selectedSetIds,
    required this.selectedRepIds,
    required this.selecting,
    required this.onDeviceChanged,
    required this.onTargetPowerChanged,
    required this.onAddSet,
    required this.onLoadTemplate,
    required this.onToggleSetSelection,
    required this.onToggleRepSelection,
    required this.onStartSelecting,
    required this.onDoneSelecting,
    required this.onSelectGroup,
    required this.onEditSelected,
    required this.onDeleteSelected,
    required this.onCopySelected,
    required this.onAddRepToSet,
    required this.onEditRepetition,
    required this.onDeleteRepetition,
    required this.onDuplicateSet,
    required this.onDeleteSet,
    required this.onReorderSets,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal:
              ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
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
                isEditing
                    ? TrainStrings.editWorkout
                    : TrainStrings.trainingConfiguration,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: colorScheme.primary,
                    ),
              ),

              SizedBox(
                  height:
                      ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),

              // Form fields widget
              TrainingFormFieldsWidget(
                nameController: nameController,
                selectedDevice: selectedDevice,
                availableDevices: availableDevices,
                selectedTargetPower: selectedTargetPower,
                repetitionCount: sets.fold<int>(
                    0, (sum, set) => sum + set.workRepCount),
                totalDurationSeconds: sets.fold<int>(
                    0, (sum, set) => sum + set.totalDurationSeconds),
                onDeviceChanged: onDeviceChanged,
                onTargetPowerChanged: onTargetPowerChanged,
              ),

              // Repetition matrix widget (now with sets)
              RepetitionMatrixWidget(
                sets: sets,
                selectedSetIds: selectedSetIds,
                selectedRepIds: selectedRepIds,
                selecting: selecting,
                targetPowerMode: selectedTargetPower,
                onAddSet: onAddSet,
                onLoadTemplate: onLoadTemplate,
                onToggleSetSelection: onToggleSetSelection,
                onToggleRepSelection: onToggleRepSelection,
                onStartSelecting: onStartSelecting,
                onDoneSelecting: onDoneSelecting,
                onSelectGroup: onSelectGroup,
                onEditSelected: onEditSelected,
                onDeleteSelected: onDeleteSelected,
                onCopySelected: onCopySelected,
                onAddRepToSet: onAddRepToSet,
                onEditRepetition: onEditRepetition,
                onDeleteRepetition: onDeleteRepetition,
                onDuplicateSet: onDuplicateSet,
                onDeleteSet: onDeleteSet,
                onReorderSets: onReorderSets,
              ),

              // Bottom spacing to account for the save button
              const SizedBox(height: _saveButtonClearance),
            ],
          ),
        ),
      ),
    );
  }
}
