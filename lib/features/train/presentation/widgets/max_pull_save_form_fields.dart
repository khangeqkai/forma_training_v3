import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../../../climbing_metrics/presentation/controllers/climbing_metrics_controller.dart';
import '../../../profile/domain/entities/climbing_grade_entity.dart';
import '../../domain/entities/session_rating_entity.dart';
import 'session_rating_form_field.dart';
import 'device_form_field.dart';
import 'notes_text_form_field.dart';
import 'weight_arrow_field.dart';
import 'climbing_grade_arrow_field.dart';
import 'max_pull_hand_maxes.dart';

class MaxPullSaveFormFields extends ConsumerWidget {
  /// Each hand's max from the session being saved, in kg; null when there is
  /// no session (the boxes are left out).
  final double? leftMaxKg;
  final double? rightMaxKg;
  final SessionRating? selectedRating;
  final TrainingDeviceEntity? selectedDevice;
  final TextEditingController notesController;
  final FocusNode notesFocusNode;
  final double? currentWeight;
  final String? currentBoulderingScale;
  final String? currentBoulderingGrade;
  final String? currentSportClimbingScale;
  final String? currentSportClimbingGrade;
  final Map<ClimbingType, Map<String, List<String>>> gradeData;
  final VoidCallback onRatingTap;
  final VoidCallback onDeviceTap;
  final VoidCallback onNotesChanged;
  final VoidCallback onWeightDecrease;
  final VoidCallback onWeightIncrease;
  final VoidCallback onBoulderingDecrease;
  final VoidCallback onBoulderingIncrease;
  final VoidCallback onSportClimbingDecrease;
  final VoidCallback onSportClimbingIncrease;
  final VoidCallback onEnsureDefaultGrades;

  const MaxPullSaveFormFields({
    super.key,
    required this.leftMaxKg,
    required this.rightMaxKg,
    required this.selectedRating,
    required this.selectedDevice,
    required this.notesController,
    required this.notesFocusNode,
    required this.currentWeight,
    required this.currentBoulderingScale,
    required this.currentBoulderingGrade,
    required this.currentSportClimbingScale,
    required this.currentSportClimbingGrade,
    required this.gradeData,
    required this.onRatingTap,
    required this.onDeviceTap,
    required this.onNotesChanged,
    required this.onWeightDecrease,
    required this.onWeightIncrease,
    required this.onBoulderingDecrease,
    required this.onBoulderingIncrease,
    required this.onSportClimbingDecrease,
    required this.onSportClimbingIncrease,
    required this.onEnsureDefaultGrades,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      child: Column(
        children: [
          // Each hand's max, tagged when it beats the edge's record
          if (leftMaxKg != null && rightMaxKg != null) ...[
            MaxPullHandMaxes(
              leftKg: leftMaxKg!,
              rightKg: rightMaxKg!,
              deviceId: selectedDevice?.id,
            ),
            SizedBox(
                height:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
          ],
          // Session rating field
          SessionRatingFormField(
            hint: 'Your session rating',
            value: selectedRating,
            onTap: onRatingTap,
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
          
          // Device field
          DeviceFormField(
            hint: 'Device',
            value: selectedDevice,
            onTap: onDeviceTap,
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
          
          // Notes field
          NotesTextFormField(
            hint: 'Notes',
            controller: notesController,
            focusNode: notesFocusNode,
            onChanged: (_) => onNotesChanged(),
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
          
          // Weight field
          WeightArrowField(
            hint: 'Your weight',
            weight: currentWeight,
            onDecrease: onWeightDecrease,
            onIncrease: onWeightIncrease,
          ),
          
          // Climbing grade fields
          ..._buildClimbingGradeFields(context, ref),
        ],
      ),
    );
  }

  List<Widget> _buildClimbingGradeFields(BuildContext context, WidgetRef ref) {
    final List<Widget> gradeFields = [];
    final metricsState = ref.watch(climbingMetricsControllerProvider);
    
    // Initialize defaults if needed
    if (gradeData.isNotEmpty && metricsState.metrics == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        onEnsureDefaultGrades();
      });
    }
    
    // Show bouldering grade field
    if (gradeData.isNotEmpty && currentBoulderingScale != null && currentBoulderingGrade != null) {
      gradeFields.add(
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
      );
      gradeFields.add(
        ClimbingGradeArrowField(
          hint: 'Bouldering grade',
          scale: currentBoulderingScale,
          grade: currentBoulderingGrade,
          onDecrease: onBoulderingDecrease,
          onIncrease: onBoulderingIncrease,
        ),
      );
    }
    
    // Show sport climbing grade field
    if (gradeData.isNotEmpty && currentSportClimbingScale != null && currentSportClimbingGrade != null) {
      gradeFields.add(
        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
      );
      gradeFields.add(
        ClimbingGradeArrowField(
          hint: 'Sport climbing grade',
          scale: currentSportClimbingScale,
          grade: currentSportClimbingGrade,
          onDecrease: onSportClimbingDecrease,
          onIncrease: onSportClimbingIncrease,
        ),
      );
    }
    
    return gradeFields;
  }
}