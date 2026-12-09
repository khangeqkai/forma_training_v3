import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/ble_constants.dart';
import '../../domain/entities/calibration_entity.dart';
import 'calibration_glass_card.dart';
import '../../../../core/theme/app_theme.dart';
import '../device_strings.dart';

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
            DeviceStrings.knownWeightKg,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: weightController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
            ],
            onChanged: (_) => onWeightChanged(),
            decoration: InputDecoration(
              hintText: DeviceStrings.enterWeightHint,
              suffixText: 'kg',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppBorderRadius.sm),
              ),
              errorText:
                  calibrationState.errorMessage?.contains('Weight') == true
                      ? calibrationState.errorMessage
                      : null,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            DeviceStrings.recommendedWeightRange(BleConstants.calibrationRecommendedMin, BleConstants.calibrationRecommendedMax),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}