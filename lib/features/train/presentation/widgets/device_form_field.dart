import 'package:flutter/material.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';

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

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: colorScheme.surface.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: hasValue
            ? Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: value!.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    value!.displayString,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: colorScheme.primary,
                          fontSize: 16,
                        ),
                  ),
                ],
              )
            : Text(
                hint,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: colorScheme.primary.withValues(alpha: 0.6),
                      fontSize: 16,
                    ),
              ),
      ),
    );
  }
}