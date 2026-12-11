import 'package:flutter/material.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../../../../core/widgets/form_field_surface.dart';
import '../../../../core/theme/app_theme.dart';

class DeviceFormField extends StatelessWidget {
  final String hint;
  final TrainingDeviceEntity? value;
  final VoidCallback? onTap;

  const DeviceFormField({
    super.key,
    required this.hint,
    this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasValue = value != null;

    return FormFieldSurface(
      onTap: onTap,
      child: hasValue
          ? Row(
              children: [
                Container(
                  width: AppComponentSizes.dot,
                  height: AppComponentSizes.dot,
                  decoration: BoxDecoration(
                    color: value!.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  value!.displayString,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: colorScheme.primary,
                      ),
                ),
              ],
            )
          : Text(
              hint,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textTertiary,
                  ),
            ),
    );
  }
}