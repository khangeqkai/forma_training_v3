import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../domain/entities/user_profile_entity.dart';

class ProfileEditForm extends ConsumerStatefulWidget {
  final UserProfileEntity profile;
  final bool isMetricUnits;
  final Function(double weight, double height) onSave;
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
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _feetController = TextEditingController();
  final _inchesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    if (widget.isMetricUnits) {
      _weightController.text = widget.profile.weightKg.toStringAsFixed(1);
      _heightController.text = widget.profile.heightCm.toStringAsFixed(0);
    } else {
      final weightLbs = UnitConverter.kgToLbs(widget.profile.weightKg);
      _weightController.text = weightLbs.toStringAsFixed(1);
      
      final heightImperial = UnitConverter.cmToFeetAndInches(widget.profile.heightCm);
      _feetController.text = heightImperial.feet.toString();
      _inchesController.text = heightImperial.inches.toString();
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    _feetController.dispose();
    _inchesController.dispose();
    super.dispose();
  }

  void _handleSave() {
    if (_formKey.currentState?.validate() ?? false) {
      double weight;
      double height;

      if (widget.isMetricUnits) {
        weight = double.tryParse(_weightController.text) ?? widget.profile.weightKg;
        height = double.tryParse(_heightController.text) ?? widget.profile.heightCm;
      } else {
        // Convert from imperial to metric
        weight = UnitConverter.lbsToKg(double.tryParse(_weightController.text) ?? widget.profile.weightLbs);
        
        final feet = int.tryParse(_feetController.text) ?? 0;
        final inches = int.tryParse(_inchesController.text) ?? 0;
        height = UnitConverter.feetAndInchesToCm(feet, inches);
      }

      widget.onSave(weight, height);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Edit Profile',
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
                          'Cancel',
                          style: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _handleSave,
                        child: const Text('Save'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildWeightField(context),
              const SizedBox(height: 16),
              _buildHeightField(context),
              const SizedBox(height: 16),
              _buildCurrentValuesInfo(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeightField(BuildContext context) {
    final theme = Theme.of(context);
    final unit = widget.isMetricUnits ? 'kg' : 'lbs';
    final minWeight = UnitConverter.getMinWeight(widget.isMetricUnits);
    final maxWeight = UnitConverter.getMaxWeight(widget.isMetricUnits);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Weight ($unit)',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _weightController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
          ],
          decoration: InputDecoration(
            suffixText: unit,
            border: const OutlineInputBorder(),
            hintText: 'Enter your weight',
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Weight is required';
            }
            final weight = double.tryParse(value);
            if (weight == null) {
              return 'Please enter a valid number';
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
            'Height (cm)',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _heightController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            decoration: const InputDecoration(
              suffixText: 'cm',
              border: OutlineInputBorder(),
              hintText: 'Enter your height',
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Height is required';
              }
              final height = double.tryParse(value);
              if (height == null) {
                return 'Please enter a valid number';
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
            'Height (ft/in)',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w500,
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
                  decoration: const InputDecoration(
                    suffixText: 'ft',
                    border: OutlineInputBorder(),
                    hintText: 'Feet',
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
              const SizedBox(width: 16),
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
                    hintText: 'Inches',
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

  Widget _buildCurrentValuesInfo(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Current Values',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Weight: ${UnitConverter.formatWeight(widget.profile.weightKg, widget.isMetricUnits)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          Text(
            'Height: ${UnitConverter.formatHeight(widget.profile.heightCm, widget.isMetricUnits)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}