import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/unit_conversion_service.dart';
import '../../../../core/utils/form_validators.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/config/app_strings.dart';
import '../../../../core/config/defaults.dart';
import '../controllers/profile_controller.dart';

class PhysicalStatsWidget extends ConsumerStatefulWidget {
  final GlobalKey<FormState> formKey;
  final ValueChanged<double> onWeightChanged;
  final ValueChanged<double> onHeightChanged;
  final double? initialWeight;
  final double? initialHeight;

  const PhysicalStatsWidget({
    super.key,
    required this.formKey,
    required this.onWeightChanged,
    required this.onHeightChanged,
    this.initialWeight,
    this.initialHeight,
  });

  @override
  ConsumerState<PhysicalStatsWidget> createState() => _PhysicalStatsWidgetState();
}

class _PhysicalStatsWidgetState extends ConsumerState<PhysicalStatsWidget> {
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _feetController = TextEditingController();
  final _inchesController = TextEditingController();

  double _currentWeight = AppDefaults.weightKg;
  double _currentHeight = AppDefaults.heightCm;

  @override
  void initState() {
    super.initState();
    // Initialize with provided values or defaults
    _currentWeight = widget.initialWeight ?? AppDefaults.weightKg;
    _currentHeight = widget.initialHeight ?? AppDefaults.heightCm;
    _updateDisplayValues();
  }

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    _feetController.dispose();
    _inchesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileControllerProvider);
    final isMetric = profileState.isMetricUnits;

    // Update display when units change
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateDisplayValues();
    });

    return Form(
      key: widget.formKey,
      child: Column(
        children: [
          _buildWeightInput(isMetric),
          AppSizedBox.heightLg,
          _buildHeightInput(isMetric),
          AppSizedBox.heightMd,
          _buildInfoCard(),
        ],
      ),
    );
  }

  Widget _buildWeightInput(bool isMetric) {
    return TextFormField(
      controller: _weightController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,1}')),
      ],
      decoration: InputDecoration(
        labelText: AppStrings.weight,
        hintText: AppStrings.enterWeight,
        suffixText: UnitConversionService.getWeightUnit(isMetric),
        border: OutlineInputBorder(
          borderRadius: AppBorderRadii.large,
        ),
        prefixIcon: const Icon(Icons.monitor_weight_outlined),
      ),
      validator: (value) {
        // Convert to kg for validation if needed
        if (value == null || value.isEmpty) {
          return 'Weight is required';
        }
        
        final inputWeight = double.tryParse(value);
        if (inputWeight == null) {
          return 'Please enter a valid weight';
        }
        
        // Convert to kg for centralized validation
        final weightKg = isMetric ? inputWeight : UnitConversionService.lbsToKg(inputWeight);
        return FormValidators.validateWeight(weightKg.toString());
      },
      onChanged: (value) {
        final weight = double.tryParse(value);
        if (weight != null) {
          _currentWeight = isMetric ? weight : UnitConversionService.lbsToKg(weight);
          widget.onWeightChanged(_currentWeight);
        }
      },
    );
  }

  Widget _buildHeightInput(bool isMetric) {
    if (isMetric) {
      return TextFormField(
        controller: _heightController,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,1}')),
        ],
        decoration: InputDecoration(
          labelText: AppStrings.height,
          hintText: AppStrings.enterHeight,
          suffixText: AppStrings.cm,
          border: OutlineInputBorder(
            borderRadius: AppBorderRadii.large,
          ),
          prefixIcon: const Icon(Icons.height_outlined),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Height is required';
          }
          
          final height = double.tryParse(value);
          if (height == null) {
            return 'Please enter a valid height';
          }
          
          // Height is already in cm for metric, use centralized validation
          return FormValidators.validateHeight(height.toString());
        },
        onChanged: (value) {
          final height = double.tryParse(value);
          if (height != null) {
            _currentHeight = height;
            widget.onHeightChanged(_currentHeight);
          }
        },
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.height,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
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
                  decoration: InputDecoration(
                    labelText: AppStrings.enterFeet,
                    hintText: '5',
                    suffixText: AppStrings.feet,
                    border: OutlineInputBorder(
                      borderRadius: AppBorderRadii.large,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Enter feet';
                    }
                    final feet = int.tryParse(value);
                    if (feet == null || feet < 3 || feet > 8) {
                      return 'Enter 3-8 ft';
                    }
                    return null;
                  },
                  onChanged: (_) => _updateHeightFromImperial(),
                ),
              ),
              AppSizedBox.widthSm,
              Expanded(
                child: TextFormField(
                  controller: _inchesController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: InputDecoration(
                    labelText: AppStrings.enterInches,
                    hintText: '10',
                    suffixText: AppStrings.inches,
                    border: OutlineInputBorder(
                      borderRadius: AppBorderRadii.large,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Enter inches';
                    }
                    final inches = int.tryParse(value);
                    if (inches == null || inches < 0 || inches > 11) {
                      return 'Enter 0-11 in';
                    }
                    return null;
                  },
                  onChanged: (_) => _updateHeightFromImperial(),
                ),
              ),
            ],
          ),
        ],
      );
    }
  }

  Widget _buildInfoCard() {
    return Container(
      padding: AppEdgeInsets.md,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
        borderRadius: AppBorderRadii.large,
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
        ),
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
              'We store all measurements in metric units. Your chosen unit system only affects how data is displayed.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _updateDisplayValues() {
    final profileState = ref.read(profileControllerProvider);
    final isMetric = profileState.isMetricUnits;

    if (isMetric) {
      _weightController.text = _currentWeight.toStringAsFixed(1);
      _heightController.text = _currentHeight.toStringAsFixed(0);
    } else {
      final weightLbs = UnitConversionService.kgToLbs(_currentWeight);
      _weightController.text = weightLbs.toStringAsFixed(1);
      
      final imperial = UnitConversionService.cmToFeetAndInches(_currentHeight);
      _feetController.text = imperial.feet.toString();
      _inchesController.text = imperial.inches.toString();
    }
  }

  void _updateHeightFromImperial() {
    final feet = int.tryParse(_feetController.text) ?? 0;
    final inches = int.tryParse(_inchesController.text) ?? 0;
    _currentHeight = UnitConversionService.feetAndInchesToCm(feet, inches);
    widget.onHeightChanged(_currentHeight);
  }
}