import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/unit_converter.dart';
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

  double _currentWeight = 70.0; // Default in kg
  double _currentHeight = 170.0; // Default in cm

  @override
  void initState() {
    super.initState();
    // Initialize with provided values or defaults
    _currentWeight = widget.initialWeight ?? 70.0;
    _currentHeight = widget.initialHeight ?? 170.0;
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
          const SizedBox(height: 24),
          _buildHeightInput(isMetric),
          const SizedBox(height: 16),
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
        labelText: 'Weight',
        hintText: 'Enter your weight',
        suffixText: UnitConverter.getWeightUnit(isMetric),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        prefixIcon: const Icon(Icons.monitor_weight_outlined),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your weight';
        }
        
        final weight = double.tryParse(value);
        if (weight == null) {
          return 'Please enter a valid weight';
        }
        
        if (!UnitConverter.isValidWeight(weight, isMetric)) {
          final min = UnitConverter.getMinWeight(isMetric).toStringAsFixed(0);
          final max = UnitConverter.getMaxWeight(isMetric).toStringAsFixed(0);
          final unit = UnitConverter.getWeightUnit(isMetric);
          return 'Weight must be between $min and $max $unit';
        }
        
        return null;
      },
      onChanged: (value) {
        final weight = double.tryParse(value);
        if (weight != null) {
          _currentWeight = isMetric ? weight : UnitConverter.lbsToKg(weight);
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
          labelText: 'Height',
          hintText: 'Enter your height',
          suffixText: 'cm',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          prefixIcon: const Icon(Icons.height_outlined),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter your height';
          }
          
          final height = double.tryParse(value);
          if (height == null) {
            return 'Please enter a valid height';
          }
          
          if (!UnitConverter.isValidHeight(height, true)) {
            return 'Height must be between 100 and 250 cm';
          }
          
          return null;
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
            'Height',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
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
                    labelText: 'Feet',
                    hintText: '5',
                    suffixText: 'ft',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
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
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _inchesController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: InputDecoration(
                    labelText: 'Inches',
                    hintText: '10',
                    suffixText: 'in',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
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
    final profileState = ref.watch(profileControllerProvider);
    final isMetric = profileState.isMetricUnits;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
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
          const SizedBox(width: 12),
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
      final weightLbs = UnitConverter.kgToLbs(_currentWeight);
      _weightController.text = weightLbs.toStringAsFixed(1);
      
      final imperial = UnitConverter.cmToFeetAndInches(_currentHeight);
      _feetController.text = imperial.feet.toString();
      _inchesController.text = imperial.inches.toString();
    }
  }

  void _updateHeightFromImperial() {
    final feet = int.tryParse(_feetController.text) ?? 0;
    final inches = int.tryParse(_inchesController.text) ?? 0;
    _currentHeight = UnitConverter.feetAndInchesToCm(feet, inches);
    widget.onHeightChanged(_currentHeight);
  }
}