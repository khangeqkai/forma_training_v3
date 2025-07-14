import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/unit_conversion_service.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/config/app_strings.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/entities/climbing_grade_entity.dart';
import '../providers/profile_providers.dart';
import '../widgets/name_input_widget.dart';

class ProfileEditForm extends ConsumerStatefulWidget {
  final UserProfileEntity profile;
  final bool isMetricUnits;
  final Function(String name, double weight, double height, String? boulderingScale, String? boulderingGrade, String? sportClimbingScale, String? sportClimbingGrade) onSave;
  final VoidCallback onCancel;

  const ProfileEditForm({
    super.key,
    required this.profile,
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
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _feetController = TextEditingController();
  final _inchesController = TextEditingController();
  
  // Dual climbing grades
  String? _boulderingScale;
  String? _boulderingGrade;
  String? _sportClimbingScale;
  String? _sportClimbingGrade;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    _nameController.text = widget.profile.name;
    
    if (widget.isMetricUnits) {
      _weightController.text = widget.profile.weightKg.toStringAsFixed(1);
      _heightController.text = widget.profile.heightCm.toStringAsFixed(0);
    } else {
      final weightLbs = UnitConversionService.kgToLbs(widget.profile.weightKg);
      _weightController.text = weightLbs.toStringAsFixed(1);
      
      final heightImperial = UnitConversionService.cmToFeetAndInches(widget.profile.heightCm);
      _feetController.text = heightImperial.feet.toString();
      _inchesController.text = heightImperial.inches.toString();
    }
    
    // Initialize dual climbing grade values
    _boulderingScale = widget.profile.boulderingScale;
    _boulderingGrade = widget.profile.boulderingGrade;
    _sportClimbingScale = widget.profile.sportClimbingScale;
    _sportClimbingGrade = widget.profile.sportClimbingGrade;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _feetController.dispose();
    _inchesController.dispose();
    super.dispose();
  }

  Future<Map<ClimbingType, Map<String, List<String>>>> _loadClimbingGrades() async {
    final repository = ref.read(climbingGradeRepositoryProvider);
    return await repository.loadClimbingGrades();
  }

  void _handleSave() {
    if ((_formKey.currentState?.validate() ?? false) && 
        (_nameFormKey.currentState?.validate() ?? false)) {
      final name = _nameController.text.trim();
      double weight;
      double height;

      if (widget.isMetricUnits) {
        weight = double.tryParse(_weightController.text) ?? widget.profile.weightKg;
        height = double.tryParse(_heightController.text) ?? widget.profile.heightCm;
      } else {
        // Convert from imperial to metric using service
        final weightLbs = double.tryParse(_weightController.text) ?? UnitConversionService.kgToLbs(widget.profile.weightKg);
        weight = UnitConversionService.lbsToKg(weightLbs);
        
        final feet = int.tryParse(_feetController.text) ?? 0;
        final inches = int.tryParse(_inchesController.text) ?? 0;
        height = UnitConversionService.feetAndInchesToCm(feet, inches);
      }

      widget.onSave(name, weight, height, _boulderingScale, _boulderingGrade, _sportClimbingScale, _sportClimbingGrade);
    }
  }

  Widget _buildNameField(BuildContext context) {
    return NameInputWidget(
      formKey: _nameFormKey,
      initialValue: widget.profile.name,
      onNameChanged: (name) {
        // Update the controller when name changes
        if (_nameController.text != name) {
          _nameController.text = name;
        }
      },
    );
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
                  Text(
                    AppStrings.editProfile,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      TextButton(
                        onPressed: widget.onCancel,
                        child: Text(
                          AppStrings.cancel,
                          style: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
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
              AppSizedBox.heightMd,
              _buildWeightField(context),
              AppSizedBox.heightMd,
              _buildHeightField(context),
              AppSizedBox.heightLg,
              _buildClimbingGradeSection(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeightField(BuildContext context) {
    final theme = Theme.of(context);
    final unit = widget.isMetricUnits ? AppStrings.kg : AppStrings.lbs;
    final minWeight = UnitConversionService.getMinWeight(widget.isMetricUnits);
    final maxWeight = UnitConversionService.getMaxWeight(widget.isMetricUnits);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${AppStrings.weight} ($unit)',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
        AppSizedBox.heightSm,
        TextFormField(
          controller: _weightController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
          ],
          decoration: InputDecoration(
            suffixText: unit,
            border: const OutlineInputBorder(),
            hintText: AppStrings.enterWeight,
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return AppStrings.weightRequired;
            }
            final weight = double.tryParse(value);
            if (weight == null) {
              return AppStrings.weightInvalid;
            }
            if (weight < minWeight || weight > maxWeight) {
              return 'Weight must be between $minWeight and $maxWeight $unit';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildHeightField(BuildContext context) {
    final theme = Theme.of(context);
    
    if (widget.isMetricUnits) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${AppStrings.height} (${AppStrings.cm})',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
          AppSizedBox.heightSm,
          TextFormField(
            controller: _heightController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            decoration: const InputDecoration(
              suffixText: 'cm',
              border: OutlineInputBorder(),
              hintText: AppStrings.enterHeight,
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return AppStrings.heightRequired;
              }
              final height = double.tryParse(value);
              if (height == null) {
                return AppStrings.heightInvalid;
              }
              if (height < 100 || height > 250) {
                return 'Height must be between 100 and 250 cm';
              }
              return null;
            },
          ),
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${AppStrings.height} (${AppStrings.ftIn})',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
          AppSizedBox.heightSm,
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _feetController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: const InputDecoration(
                    suffixText: 'ft',
                    border: OutlineInputBorder(),
                    hintText: AppStrings.enterFeet,
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Required';
                    }
                    final feet = int.tryParse(value);
                    if (feet == null || feet < 3 || feet > 8) {
                      return '3-8 ft';
                    }
                    return null;
                  },
                ),
              ),
              AppSizedBox.widthMd,
              Expanded(
                child: TextFormField(
                  controller: _inchesController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: const InputDecoration(
                    suffixText: 'in',
                    border: OutlineInputBorder(),
                    hintText: AppStrings.enterInches,
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Required';
                    }
                    final inches = int.tryParse(value);
                    if (inches == null || inches < 0 || inches > 11) {
                      return '0-11 in';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      );
    }
  }


  Widget _buildClimbingGradeSection(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Climbing Grades',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
        AppSizedBox.heightSm,
        _buildBoulderingSection(context),
        AppSizedBox.heightMd,
        _buildSportClimbingSection(context),
      ],
    );
  }

  Widget _buildBoulderingSection(BuildContext context) {
    final theme = Theme.of(context);
    
    return FutureBuilder<Map<ClimbingType, Map<String, List<String>>>>(
      future: _loadClimbingGrades(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 60,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        
        if (snapshot.hasError) {
          return Text('Error loading climbing grades: ${snapshot.error}');
        }
        
        final gradeData = snapshot.data ?? {};
        final boulderingScales = gradeData[const ClimbingType.bouldering()]?.keys.toList() ?? [];
        final boulderingGrades = _boulderingScale != null 
            ? (gradeData[const ClimbingType.bouldering()]?[_boulderingScale] ?? [])
            : <String>[];
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bouldering Grade (Optional)',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            AppSizedBox.heightSm,
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: boulderingScales.contains(_boulderingScale) ? _boulderingScale : null,
                    decoration: const InputDecoration(
                      hintText: 'Scale',
                      border: OutlineInputBorder(),
                    ),
                    items: boulderingScales
                        .map((scale) => DropdownMenuItem(
                              value: scale,
                              child: Text(scale),
                        ))
                    .toList(),
                onChanged: (scale) => setState(() {
                  _boulderingScale = scale;
                  _boulderingGrade = null; // Reset grade when scale changes
                }),
              ),
            ),
                AppSizedBox.widthMd,
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: boulderingGrades.contains(_boulderingGrade) ? _boulderingGrade : null,
                    decoration: const InputDecoration(
                      hintText: 'Grade',
                      border: OutlineInputBorder(),
                    ),
                    items: boulderingGrades
                        .map((grade) => DropdownMenuItem(
                              value: grade,
                              child: Text(grade),
                            ))
                        .toList(),
                    onChanged: (grade) => setState(() => _boulderingGrade = grade),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildSportClimbingSection(BuildContext context) {
    final theme = Theme.of(context);
    
    return FutureBuilder<Map<ClimbingType, Map<String, List<String>>>>(
      future: _loadClimbingGrades(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 60,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        
        if (snapshot.hasError) {
          return Text('Error loading climbing grades: ${snapshot.error}');
        }
        
        final gradeData = snapshot.data ?? {};
        final sportClimbingScales = gradeData[const ClimbingType.sportClimbing()]?.keys.toList() ?? [];
        final sportClimbingGrades = _sportClimbingScale != null 
            ? (gradeData[const ClimbingType.sportClimbing()]?[_sportClimbingScale] ?? [])
            : <String>[];
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sport Climbing Grade (Optional)',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            AppSizedBox.heightSm,
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: sportClimbingScales.contains(_sportClimbingScale) ? _sportClimbingScale : null,
                    decoration: const InputDecoration(
                      hintText: 'Scale',
                      border: OutlineInputBorder(),
                    ),
                    items: sportClimbingScales
                        .map((scale) => DropdownMenuItem(
                              value: scale,
                          child: Text(scale),
                        ))
                    .toList(),
                onChanged: (scale) => setState(() {
                  _sportClimbingScale = scale;
                  _sportClimbingGrade = null; // Reset grade when scale changes
                }),
              ),
            ),
                AppSizedBox.widthMd,
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: sportClimbingGrades.contains(_sportClimbingGrade) ? _sportClimbingGrade : null,
                    decoration: const InputDecoration(
                      hintText: 'Grade',
                      border: OutlineInputBorder(),
                    ),
                    items: sportClimbingGrades
                        .map((grade) => DropdownMenuItem(
                              value: grade,
                              child: Text(grade),
                            ))
                        .toList(),
                    onChanged: (grade) => setState(() => _sportClimbingGrade = grade),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

}