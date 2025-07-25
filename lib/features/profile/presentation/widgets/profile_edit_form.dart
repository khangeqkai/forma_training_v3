import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/config/app_strings.dart';
import '../../../../core/services/unit_conversion_service.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/entities/climbing_grade_entity.dart';
import '../../../climbing_metrics/domain/entities/climbing_metrics_entity.dart';
import '../widgets/name_input_widget.dart';
import '../widgets/onboarding_form_field.dart';
import '../widgets/modals/gender_picker_modal.dart';
import '../widgets/modals/climbing_grade_picker_modal.dart';
import '../widgets/modals/height_weight_picker_modal.dart';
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
  final _nameFormKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  // Climbing metrics state
  Gender? _gender;
  double? _height; // in cm
  double? _weight; // in kg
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
    _nameController.text = widget.profile.name;

    if (widget.climbingMetrics != null) {
      final metrics = widget.climbingMetrics!;
      _gender = metrics.gender;
      _height = metrics.heightCm;
      _weight = metrics.weightKg;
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
    _nameController.dispose();
    super.dispose();
  }

  void _handleSave() {
    if ((_formKey.currentState?.validate() ?? false) &&
        (_nameFormKey.currentState?.validate() ?? false)) {
      final name = _nameController.text.trim();

      ClimbingMetricsEntity? updatedMetrics;

      if (widget.climbingMetrics != null) {
        updatedMetrics = widget.climbingMetrics!.copyWith(
          gender: _gender ?? widget.climbingMetrics!.gender,
          weightKg: _weight ?? widget.climbingMetrics!.weightKg,
          heightCm: _height ?? widget.climbingMetrics!.heightCm,
          boulderingScale: _boulderingScale,
          boulderingGrade: _boulderingGrade,
          sportClimbingScale: _sportClimbingScale,
          sportClimbingGrade: _sportClimbingGrade,
          updatedAt: DateTime.now(),
        );
      }

      widget.onSave(name, updatedMetrics);
    }
  }

  // Display methods
  String _getGenderDisplay() {
    if (_gender == null) return '';
    return _gender!.when(
      male: () => 'Male',
      female: () => 'Female',
      other: () => 'Other',
    );
  }

  String _getBoulderingDisplay() {
    if (_boulderingScale == null || _boulderingGrade == null) return '';
    return '$_boulderingScale - $_boulderingGrade';
  }

  String _getSportClimbingDisplay() {
    if (_sportClimbingScale == null || _sportClimbingGrade == null) return '';
    return '$_sportClimbingScale - $_sportClimbingGrade';
  }
  
  String _getHeightWeightDisplay() {
    if (_height == null || _weight == null) return '';
    
    if (widget.isMetricUnits) {
      return '${_height!.toStringAsFixed(0)} cm, ${_weight!.toStringAsFixed(1)} kg';
    } else {
      final weightLbs = UnitConversionService.kgToLbs(_weight!);
      final heightImperial = UnitConversionService.cmToFeetAndInches(_height!);
      return '${heightImperial.feet}\'${heightImperial.inches}", ${weightLbs.toStringAsFixed(1)} lbs';
    }
  }

  // Modal methods
  void _showGenderPicker(BuildContext context) async {
    if (_isModalOpen) return;
    _isModalOpen = true;

    await Future.delayed(const Duration(milliseconds: 200));

    if (!mounted) {
      _isModalOpen = false;
      return;
    }

    // Set default if no value exists
    if (_gender == null) {
      setState(() {
        _gender = const Gender.male();
      });
    }

    if (!context.mounted) {
      _isModalOpen = false;
      return;
    }

    await showCupertinoModalPopup(
      context: context,
      builder: (modalContext) => GenderPickerModal(
        initialGender: _gender,
        onGenderChanged: (gender) {
          setState(() {
            _gender = gender;
          });
        },
      ),
    );

    _isModalOpen = false;
  }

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
  
  void _showHeightWeightPicker(BuildContext context) async {
    if (_isModalOpen) return;
    _isModalOpen = true;
    
    await Future.delayed(const Duration(milliseconds: 200));
    
    if (!mounted) {
      _isModalOpen = false;
      return;
    }
    
    // Set defaults if no values exist
    if (_height == null) {
      setState(() {
        _height = 170.0;
      });
    }
    if (_weight == null) {
      setState(() {
        _weight = 70.0;
      });
    }
    
    if (!context.mounted) {
      _isModalOpen = false;
      return;
    }
    
    await showCupertinoModalPopup(
      context: context,
      builder: (modalContext) => HeightWeightPickerModal(
        initialHeight: _height,
        initialWeight: _weight,
        isMetric: widget.isMetricUnits,
        onHeightChanged: (height) {
          setState(() {
            _height = height;
          });
        },
        onWeightChanged: (weight) {
          setState(() {
            _weight = weight;
          });
        },
        onToggleUnits: () {
          // Units are controlled by profile settings, not within this modal
          // We could potentially add this functionality later if needed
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
              _buildNameField(context),
              if (widget.climbingMetrics != null) ...[
                AppSizedBox.heightMd,
                _buildGenderField(context),
                AppSizedBox.heightMd,
                _buildHeightWeightField(context),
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

  Widget _buildNameField(BuildContext context) {
    return NameInputWidget(
      formKey: _nameFormKey,
      initialValue: widget.profile.name,
      onNameChanged: (name) {
        if (_nameController.text != name) {
          _nameController.text = name;
        }
      },
    );
  }

  Widget _buildGenderField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gender',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
        ),
        AppSizedBox.heightSm,
        OnboardingFormField(
          hint: 'gender',
          value: _getGenderDisplay(),
          onTap: () => _showGenderPicker(context),
        ),
      ],
    );
  }

  Widget _buildHeightWeightField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Height & Weight',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
        AppSizedBox.heightSm,
        OnboardingFormField(
          hint: 'height & weight',
          value: _getHeightWeightDisplay(),
          onTap: () => _showHeightWeightPicker(context),
        ),
      ],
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
