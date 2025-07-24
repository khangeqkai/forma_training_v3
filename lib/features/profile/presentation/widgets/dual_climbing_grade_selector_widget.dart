import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../domain/entities/climbing_grade_entity.dart';
import '../providers/profile_providers.dart';
import 'climbing_grade_picker_widget.dart';

/// Widget for selecting both bouldering and sport climbing grades during onboarding
class DualClimbingGradeSelectorWidget extends ConsumerStatefulWidget {
  final String? initialBoulderingScale;
  final String? initialBoulderingGrade;
  final String? initialSportClimbingScale;
  final String? initialSportClimbingGrade;
  final ValueChanged<String?> onBoulderingScaleChanged;
  final ValueChanged<String?> onBoulderingGradeChanged;
  final ValueChanged<String?> onSportClimbingScaleChanged;
  final ValueChanged<String?> onSportClimbingGradeChanged;
  final bool allowUnknown;

  const DualClimbingGradeSelectorWidget({
    super.key,
    this.initialBoulderingScale,
    this.initialBoulderingGrade,
    this.initialSportClimbingScale,
    this.initialSportClimbingGrade,
    required this.onBoulderingScaleChanged,
    required this.onBoulderingGradeChanged,
    required this.onSportClimbingScaleChanged,
    required this.onSportClimbingGradeChanged,
    this.allowUnknown = true,
  });

  @override
  ConsumerState<DualClimbingGradeSelectorWidget> createState() =>
      _DualClimbingGradeSelectorWidgetState();
}

class _DualClimbingGradeSelectorWidgetState
    extends ConsumerState<DualClimbingGradeSelectorWidget> {
  String? _boulderingScale;
  String? _boulderingGrade;
  String? _sportClimbingScale;
  String? _sportClimbingGrade;

  @override
  void initState() {
    super.initState();
    _boulderingScale = widget.initialBoulderingScale;
    _boulderingGrade = widget.initialBoulderingGrade;
    _sportClimbingScale = widget.initialSportClimbingScale;
    _sportClimbingGrade = widget.initialSportClimbingGrade;
  }

  Future<Map<ClimbingType, Map<String, List<String>>>>
      _loadClimbingGrades() async {
    final repository = ref.read(climbingGradeRepositoryProvider);
    return await repository.loadClimbingGrades();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<ClimbingType, Map<String, List<String>>>>(
      future: _loadClimbingGrades(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Failed to load climbing grades: ${snapshot.error}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
          );
        }

        final gradeData = snapshot.data ?? {};
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBoulderingSection(context, gradeData),
            AppSizedBox.heightXl,
            _buildSportClimbingSection(context, gradeData),
            AppSizedBox.heightLg,
            _buildValidationMessage(context),
          ],
        );
      },
    );
  }

  Widget _buildBoulderingSection(BuildContext context,
      Map<ClimbingType, Map<String, List<String>>> gradeData) {
    final colorScheme = Theme.of(context).colorScheme;
    final boulderingData = gradeData[const ClimbingType.bouldering()] ?? {};

    return Container(
      padding: AppEdgeInsets.lg,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: AppBorderRadii.extraLarge,
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.terrain,
                color: colorScheme.primary,
                size: 24,
              ),
              AppSizedBox.widthSm,
              Expanded(
                child: Text(
                  'Bouldering Grade',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                        fontSize:
                            (Theme.of(context).textTheme.titleLarge?.fontSize ??
                                    22) *
                                ResponsiveUtils.responsiveFontScale(context),
                      ),
                ),
              ),
            ],
          ),
          AppSizedBox.heightSm,
          Text(
            'Select your highest bouldering grade',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
          AppSizedBox.heightMd,
          ClimbingGradePickerWidget(
            scaleData: boulderingData,
            initialScale: _boulderingScale,
            initialGrade: _boulderingGrade,
            onScaleChanged: (scale) {
              setState(() {
                _boulderingScale = scale;
                _boulderingGrade = null; // Reset grade when scale changes
              });
              widget.onBoulderingScaleChanged(scale);
              widget.onBoulderingGradeChanged(null);
            },
            onGradeChanged: (grade) {
              setState(() {
                _boulderingGrade = grade;
              });
              widget.onBoulderingGradeChanged(grade);
            },
            allowUnknown: widget.allowUnknown,
          ),
        ],
      ),
    );
  }

  Widget _buildSportClimbingSection(BuildContext context,
      Map<ClimbingType, Map<String, List<String>>> gradeData) {
    final colorScheme = Theme.of(context).colorScheme;
    final sportClimbingData =
        gradeData[const ClimbingType.sportClimbing()] ?? {};

    return Container(
      padding: AppEdgeInsets.lg,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: AppBorderRadii.extraLarge,
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.landscape,
                color: colorScheme.primary,
                size: 24,
              ),
              AppSizedBox.widthSm,
              Expanded(
                child: Text(
                  'Sport Climbing Grade',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                        fontSize:
                            (Theme.of(context).textTheme.titleLarge?.fontSize ??
                                    22) *
                                ResponsiveUtils.responsiveFontScale(context),
                      ),
                ),
              ),
            ],
          ),
          AppSizedBox.heightSm,
          Text(
            'Select your highest sport climbing grade',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
          AppSizedBox.heightMd,
          ClimbingGradePickerWidget(
            scaleData: sportClimbingData,
            initialScale: _sportClimbingScale,
            initialGrade: _sportClimbingGrade,
            onScaleChanged: (scale) {
              setState(() {
                _sportClimbingScale = scale;
                _sportClimbingGrade = null; // Reset grade when scale changes
              });
              widget.onSportClimbingScaleChanged(scale);
              widget.onSportClimbingGradeChanged(null);
            },
            onGradeChanged: (grade) {
              setState(() {
                _sportClimbingGrade = grade;
              });
              widget.onSportClimbingGradeChanged(grade);
            },
            allowUnknown: widget.allowUnknown,
          ),
        ],
      ),
    );
  }

  Widget _buildValidationMessage(BuildContext context) {
    final hasAnyGrade =
        (_boulderingScale != null && _boulderingGrade != null) ||
            (_sportClimbingScale != null && _sportClimbingGrade != null);

    if (hasAnyGrade) return const SizedBox.shrink();

    return Container(
      padding: AppEdgeInsets.md,
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .primaryContainer
            .withValues(alpha: 0.3),
        borderRadius: AppBorderRadii.large,
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            color: Theme.of(context).colorScheme.primary,
            size: 20,
          ),
          AppSizedBox.widthSm,
          Expanded(
            child: Text(
              'Please select at least one climbing grade to continue',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  /// Returns true if at least one grade is selected
  bool get isValid =>
      (_boulderingScale != null && _boulderingGrade != null) ||
      (_sportClimbingScale != null && _sportClimbingGrade != null);
}
