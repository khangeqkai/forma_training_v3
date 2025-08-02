import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../core/ble_constants.dart';
import '../../domain/entities/calibration_entity.dart';
import 'calibration_glass_card.dart';

class CalibrationWeightInputCard extends StatelessWidget {
  final CalibrationEntity calibrationState;
  final TextEditingController weightController;
  final VoidCallback onWeightChanged;

  const CalibrationWeightInputCard({
    super.key,
    required this.calibrationState,
    required this.weightController,
    required this.onWeightChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CalibrationGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Known Weight (kg)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.smMd),
          TextField(
            controller: weightController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
            ],
            onChanged: (_) => onWeightChanged(),
            decoration: InputDecoration(
              hintText: 'Enter weight in kg (e.g., 5.0)',
              suffixText: 'kg',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppBorderRadius.small),
              ),
              errorText:
                  calibrationState.errorMessage?.contains('Weight') == true
                      ? calibrationState.errorMessage
                      : null,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Recommended range: ${BleConstants.calibrationRecommendedMin}-${BleConstants.calibrationRecommendedMax}kg',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}