import 'package:flutter/material.dart';
import '../../../../core/widgets/form_field_surface.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';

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
              fontSize: GridTypography.size16,
              height: GridTypography.height16,
            ),
        decoration: InputDecoration(
          hintText: 'nickname',
          hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: colorScheme.primary.withValues(alpha: 0.6),
                fontSize: GridTypography.size16,
                height: GridTypography.height16,
              ),
          border: InputBorder.none,
          contentPadding: AppEdgeInsets.formField,
          counterStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.primary.withValues(alpha: 0.6),
              ),
        ),
        onChanged: onChanged,
        validator: validator,
        textCapitalization: TextCapitalization.words,
      ),
    );
  }
}