import 'package:flutter/material.dart';
import '../../../../core/widgets/form_field_surface.dart';
import '../../../../core/theme/app_theme.dart';
import '../training_devices_strings.dart';

class DeviceNicknameInputWidget extends StatelessWidget {
  final String initialValue;
  final Function(String) onChanged;
  final String? Function(String?)? validator;

  const DeviceNicknameInputWidget({
    super.key,
    required this.initialValue,
    required this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return FormFieldSurface(
      fixedHeight: false,
      child: TextFormField(
        initialValue: initialValue,
        maxLength: 32,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: colorScheme.primary,
            ),
        decoration: InputDecoration(
          hintText: TrainingDevicesStrings.nicknameHint,
          hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: colorScheme.primary.withValues(alpha: AppOpacity.x60),
              ),
          counterStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.primary.withValues(alpha: AppOpacity.x60),
              ),
        ),
        onChanged: onChanged,
        validator: validator,
        textCapitalization: TextCapitalization.words,
      ),
    );
  }
}