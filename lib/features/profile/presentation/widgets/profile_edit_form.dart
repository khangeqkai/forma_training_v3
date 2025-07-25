import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/config/app_strings.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/entities/climbing_grade_entity.dart';
import '../../../climbing_metrics/domain/entities/climbing_metrics_entity.dart';
import '../widgets/onboarding_form_field.dart';
import '../widgets/modals/climbing_grade_picker_modal.dart';
import '../providers/profile_providers.dart';

class ProfileEditForm extends ConsumerStatefulWidget {
  final UserProfileEntity profile;
  final ClimbingMetricsEntity? climbingMetrics;
  final bool isMetricUnits;
  final Function(String name, ClimbingMetricsEntity? updatedMetrics) onSave;
  final VoidCallback onCancel;

  const ProfileEditForm({
    super.key,
    required this.profile,
    this.climbingMetrics,
    required this.isMetricUnits,
    required this.onSave,
    required this.onCancel,
  });

  @override
  ConsumerState<ProfileEditForm> createState() => _ProfileEditFormState();
}

class _ProfileEditFormState extends ConsumerState<ProfileEditForm> {
  final _formKey = GlobalKey<FormState>();

  // Climbing metrics state
  String? _boulderingScale;
  String? _boulderingGrade;
  String? _sportClimbingScale;
  String? _sportClimbingGrade;

  // Modal state and climbing grades data
  bool _isModalOpen = false;
  Map<ClimbingType, Map<String, List<String>>>? _climbingGrades;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    if (widget.climbingMetrics != null) {
      final metrics = widget.climbingMetrics!;
      _boulderingScale = metrics.boulderingScale;
      _boulderingGrade = metrics.boulderingGrade;
      _sportClimbingScale = metrics.sportClimbingScale;
      _sportClimbingGrade = metrics.sportClimbingGrade;
    }

    // Load climbing grades
    _loadClimbingGrades();
  }

  Future<void> _loadClimbingGrades() async {
    try {
      final repository = ref.read(climbingGradeRepositoryProvider);
      _climbingGrades = await repository.loadClimbingGrades();
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      // Handle error silently or show error message
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _handleSave() {
    if (_formKey.currentState?.validate() ?? false) {
      ClimbingMetricsEntity? updatedMetrics;

      if (widget.climbingMetrics != null) {
        updatedMetrics = widget.climbingMetrics!.copyWith(
          boulderingScale: _boulderingScale,
          boulderingGrade: _boulderingGrade,
          sportClimbingScale: _sportClimbingScale,
          sportClimbingGrade: _sportClimbingGrade,
          updatedAt: DateTime.now(),
        );
      }

      // Pass empty string for name since we're not editing it anymore
      widget.onSave('', updatedMetrics);
    }
  }

  // Display methods

  String _getBoulderingDisplay() {
    if (_boulderingScale == null || _boulderingGrade == null) return '';
    return '$_boulderingScale - $_boulderingGrade';
  }

  String _getSportClimbingDisplay() {
    if (_sportClimbingScale == null || _sportClimbingGrade == null) return '';
    return '$_sportClimbingScale - $_sportClimbingGrade';
  }
  

  // Modal methods

  void _showBoulderingPicker(BuildContext context) async {
    if (_isModalOpen || _climbingGrades == null) return;
    _isModalOpen = true;

    await Future.delayed(const Duration(milliseconds: 200));

    if (!mounted) {
      _isModalOpen = false;
      return;
    }

    const boulderingType = ClimbingType.bouldering();
    final availableGrades = _climbingGrades![boulderingType] ?? {};

    // Set defaults if no values exist
    if (_boulderingScale == null && availableGrades.isNotEmpty) {
      final defaultScale = availableGrades.keys.first;
      final defaultGrade = availableGrades[defaultScale]?.first;
      setState(() {
        _boulderingScale = defaultScale;
        _boulderingGrade = defaultGrade;
      });
    }

    if (!context.mounted) {
      _isModalOpen = false;
      return;
    }

    await showCupertinoModalPopup(
      context: context,
      builder: (modalContext) => ClimbingGradePickerModal(
        climbingType: boulderingType,
        initialScale: _boulderingScale,
        initialGrade: _boulderingGrade,
        availableGrades: availableGrades,
        onScaleChanged: (scale) {
          setState(() {
            _boulderingScale = scale;
            _boulderingGrade = null; // Reset grade when scale changes
          });
        },
        onGradeChanged: (grade) {
          setState(() {
            _boulderingGrade = grade;
          });
        },
      ),
    );

    _isModalOpen = false;
  }

  void _showSportClimbingPicker(BuildContext context) async {
    if (_isModalOpen || _climbingGrades == null) return;
    _isModalOpen = true;

    await Future.delayed(const Duration(milliseconds: 200));

    if (!mounted) {
      _isModalOpen = false;
      return;
    }

    const sportClimbingType = ClimbingType.sportClimbing();
    final availableGrades = _climbingGrades![sportClimbingType] ?? {};

    // Set defaults if no values exist
    if (_sportClimbingScale == null && availableGrades.isNotEmpty) {
      final defaultScale = availableGrades.keys.first;
      final defaultGrade = availableGrades[defaultScale]?.first;
      setState(() {
        _sportClimbingScale = defaultScale;
        _sportClimbingGrade = defaultGrade;
      });
    }

    if (!context.mounted) {
      _isModalOpen = false;
      return;
    }

    await showCupertinoModalPopup(
      context: context,
      builder: (modalContext) => ClimbingGradePickerModal(
        climbingType: sportClimbingType,
        initialScale: _sportClimbingScale,
        initialGrade: _sportClimbingGrade,
        availableGrades: availableGrades,
        onScaleChanged: (scale) {
          setState(() {
            _sportClimbingScale = scale;
            _sportClimbingGrade = null; // Reset grade when scale changes
          });
        },
        onGradeChanged: (grade) {
          setState(() {
            _sportClimbingGrade = grade;
          });
        },
      ),
    );

    _isModalOpen = false;
  }
  

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: AppEdgeInsets.md,
      child: Padding(
        padding: AppEdgeInsets.md,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.editProfile,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: (theme.textTheme.titleLarge?.fontSize ?? 22) *
                            ResponsiveUtils.responsiveFontScale(context),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        onPressed: widget.onCancel,
                        child: Text(
                          AppStrings.cancel,
                          style: TextStyle(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.7)),
                        ),
                      ),
                      AppSizedBox.widthSm,
                      ElevatedButton(
                        onPressed: _handleSave,
                        child: const Text(AppStrings.save),
                      ),
                    ],
                  ),
                ],
              ),
              AppSizedBox.heightLg,
              if (widget.climbingMetrics != null) ...[
                AppSizedBox.heightMd,
                _buildBoulderingField(context),
                AppSizedBox.heightMd,
                _buildSportClimbingField(context),
              ],
            ],
          ),
        ),
      ),
    );
  }




  Widget _buildBoulderingField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bouldering Grade',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
        ),
        AppSizedBox.heightSm,
        OnboardingFormField(
          hint: 'bouldering',
          value: _getBoulderingDisplay(),
          onTap: () => _showBoulderingPicker(context),
        ),
      ],
    );
  }

  Widget _buildSportClimbingField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sport Climbing Grade',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
        ),
        AppSizedBox.heightSm,
        OnboardingFormField(
          hint: 'sport',
          value: _getSportClimbingDisplay(),
          onTap: () => _showSportClimbingPicker(context),
        ),
      ],
    );
  }
}
