import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../../../climbing_metrics/domain/entities/climbing_metrics_entity.dart';
import '../../../climbing_metrics/presentation/controllers/climbing_metrics_controller.dart';
import '../../domain/entities/climbing_grade_entity.dart';
import '../controllers/profile_controller.dart';
import '../profile_strings.dart';
import '../providers/profile_providers.dart';
import '../utils/body_measurements_format.dart';
import '../widgets/modals/climbing_grade_picker_modal.dart';
import '../widgets/modals/height_weight_picker_modal.dart';
import '../widgets/onboarding_form_field.dart';

/// Changes the body and climbing details set in onboarding. Each picker saves
/// when the user confirms it; dismissing a picker changes nothing.
class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  bool _pickerOpen = false;

  @override
  Widget build(BuildContext context) {
    final metrics = ref.watch(climbingMetricsControllerProvider).metrics;
    final isMetric = ref.watch(profileControllerProvider).isMetricUnits;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final gap = ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: Stack(
          children: [
            SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.pageContent),
                  ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.pageContent),
                  ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.pageContent),
                  BottomBarGeometry.of(context).contentClearance,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ProfileStrings.editProfile,
                      style: textTheme.headlineMedium
                          ?.copyWith(color: colorScheme.primary),
                    ),
                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.chartBaseline)),
                    if (metrics == null)
                      Text(
                        ProfileStrings.profileNotLoaded,
                        style: textTheme.bodyMedium
                            ?.copyWith(color: colorScheme.primary),
                      )
                    else ...[
                      _LabelledField(
                        label: ProfileStrings.heightAndWeight,
                        value: BodyMeasurementsFormat.heightAndWeight(
                            metrics, isMetric),
                        onTap: () => _editHeightWeight(metrics),
                      ),
                      SizedBox(height: gap),
                      _LabelledField(
                        label: ProfileStrings.bouldering,
                        value: metrics.boulderingGradeDisplay ??
                            ProfileStrings.gradeNotSet,
                        onTap: () => _editGrade(metrics, bouldering: true),
                      ),
                      SizedBox(height: gap),
                      _LabelledField(
                        label: ProfileStrings.sportClimbing,
                        value: metrics.sportClimbingGradeDisplay ??
                            ProfileStrings.gradeNotSet,
                        onTap: () => _editGrade(metrics, bouldering: false),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            UnifiedBottomBar.backOnly(
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editHeightWeight(ClimbingMetricsEntity metrics) async {
    if (_pickerOpen) return;
    _pickerOpen = true;
    double? height;
    double? weight;
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (_) => HeightWeightPickerModal(
        initialHeight: metrics.heightCm,
        initialWeight: metrics.weightKg,
        onHeightChanged: (value) => height = value,
        onWeightChanged: (value) => weight = value,
      ),
    );
    _pickerOpen = false;
    if (!mounted || (height == null && weight == null)) return;
    final latest = _latestMetrics();
    if (latest == null) return;
    await ref
        .read(climbingMetricsControllerProvider.notifier)
        .updateClimbingMetrics(
          currentMetrics: latest,
          height: height,
          weight: weight,
        );
    _reportSaveError();
  }

  /// The metrics as they are now, after a picker that may have stayed open
  /// while a sync changed them, so a save never writes back older values.
  ClimbingMetricsEntity? _latestMetrics() {
    final latest = ref.read(climbingMetricsControllerProvider).metrics;
    if (latest == null) {
      SnackBarService.showError(context, ProfileStrings.profileNotLoaded);
    }
    return latest;
  }

  Future<void> _editGrade(
    ClimbingMetricsEntity metrics, {
    required bool bouldering,
  }) async {
    if (_pickerOpen) return;
    _pickerOpen = true;
    final type = bouldering
        ? const ClimbingType.bouldering()
        : const ClimbingType.sportClimbing();
    final Map<ClimbingType, Map<String, List<String>>> table;
    try {
      table = await ref.read(getClimbingGradesUseCaseProvider).call();
    } catch (e) {
      _pickerOpen = false;
      if (mounted) {
        SnackBarService.showError(
            context, ProfileStrings.failedToLoadClimbingGrades(e));
      }
      return;
    }
    if (!mounted) {
      _pickerOpen = false;
      return;
    }
    final choice = await showCupertinoModalPopup<ClimbingGradeChoice>(
      context: context,
      builder: (_) => ClimbingGradePickerModal(
        climbingType: type,
        initialScale:
            bouldering ? metrics.boulderingScale : metrics.sportClimbingScale,
        initialGrade:
            bouldering ? metrics.boulderingGrade : metrics.sportClimbingGrade,
        availableGrades: table[type] ?? const {},
      ),
    );
    _pickerOpen = false;
    if (choice == null || !mounted) return;
    final latest = _latestMetrics();
    if (latest == null) return;
    await ref.read(climbingMetricsControllerProvider.notifier).setGrade(
          currentMetrics: latest,
          bouldering: bouldering,
          scale: choice.scale,
          grade: choice.grade,
        );
    _reportSaveError();
  }

  void _reportSaveError() {
    if (!mounted) return;
    final error = ref.read(climbingMetricsControllerProvider).error;
    if (error != null) {
      SnackBarService.showError(
          context, ProfileStrings.couldNotSaveProfile(error));
    }
  }
}

/// A caption over a tappable field, so the field can show its value.
class _LabelledField extends StatelessWidget {
  const _LabelledField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.primary.withValues(alpha: AppOpacity.x80),
              ),
        ),
        AppSizedBox.heightSm,
        OnboardingFormField(hint: label, value: value, onTap: onTap),
      ],
    );
  }
}
