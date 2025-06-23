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
  bool _isUpdatingControllers = false;
  bool _wasMetric = true;

  @override
  void initState() {
    super.initState();
    // Initialize with provided values or defaults
    _currentWeight = widget.initialWeight ?? AppDefaults.weightKg;
    _currentHeight = widget.initialHeight ?? AppDefaults.heightCm;
    
    // Set initial metric state and update display
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profileState = ref.read(profileControllerProvider);
      _wasMetric = profileState.isMetricUnits;
      _updateDisplayValues();
    });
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

    // Only update display when units actually change, not on every build
    if (_wasMetric != isMetric) {
      _wasMetric = isMetric;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _updateDisplayValues();
      });
    }

    return Form(
      key: widget.formKey,
      child: Column(
        children: [
          _buildWeightInput(isMetric),
          AppSizedBox.heightLg,
          _buildHeightInput(isMetric),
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
        border: const OutlineInputBorder(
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
        if (_isUpdatingControllers) return;
        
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
        decoration: const InputDecoration(
          labelText: AppStrings.height,
          hintText: AppStrings.enterHeight,
          suffixText: AppStrings.cm,
          border: OutlineInputBorder(
            borderRadius: AppBorderRadii.large,
          ),
          prefixIcon: Icon(Icons.height_outlined),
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
          if (_isUpdatingControllers) return;
          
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
                  decoration: const InputDecoration(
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
                  decoration: const InputDecoration(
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

  void _updateDisplayValues() {
    _isUpdatingControllers = true;
    
    final profileState = ref.read(profileControllerProvider);
    final isMetric = profileState.isMetricUnits;

    if (isMetric) {
      // Only update if controller text differs from expected value
      final expectedWeight = _currentWeight.toStringAsFixed(1);
      final expectedHeight = _currentHeight.toStringAsFixed(0);
      
      if (_weightController.text != expectedWeight) {
        _weightController.text = expectedWeight;
      }
      if (_heightController.text != expectedHeight) {
        _heightController.text = expectedHeight;
      }
    } else {
      final weightLbs = UnitConversionService.kgToLbs(_currentWeight);
      final expectedWeight = weightLbs.toStringAsFixed(1);
      
      if (_weightController.text != expectedWeight) {
        _weightController.text = expectedWeight;
      }
      
      final imperial = UnitConversionService.cmToFeetAndInches(_currentHeight);
      final expectedFeet = imperial.feet.toString();
      final expectedInches = imperial.inches.toString();
      
      if (_feetController.text != expectedFeet) {
        _feetController.text = expectedFeet;
      }
      if (_inchesController.text != expectedInches) {
        _inchesController.text = expectedInches;
      }
    }
    
    _isUpdatingControllers = false;
  }

  void _updateHeightFromImperial() {
    final feet = int.tryParse(_feetController.text) ?? 0;
    final inches = int.tryParse(_inchesController.text) ?? 0;
    _currentHeight = UnitConversionService.feetAndInchesToCm(feet, inches);
    widget.onHeightChanged(_currentHeight);
  }
}