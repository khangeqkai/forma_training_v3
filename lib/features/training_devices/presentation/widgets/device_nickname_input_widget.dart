import 'package:flutter/material.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';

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

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextFormField(
        initialValue: initialValue,
        maxLength: 16,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: colorScheme.primary,
              fontSize: 16,
            ),
        decoration: InputDecoration(
          hintText: 'nickname',
          hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: colorScheme.primary.withValues(alpha: 0.6),
                fontSize: 16,
              ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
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