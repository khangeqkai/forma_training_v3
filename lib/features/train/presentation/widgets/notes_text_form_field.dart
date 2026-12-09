import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/widgets/form_field_surface.dart';
import '../../../../core/theme/app_theme.dart';

class NotesTextFormField extends StatelessWidget {
  final String hint;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final Function(String)? onChanged;
  final int maxLength = 64;

  const NotesTextFormField({
    super.key,
    required this.hint,
    required this.controller,
    this.focusNode,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return FormFieldSurface(
      fixedHeight: false,
      child: Stack(
        children: [
          TextFormField(
            controller: controller,
            focusNode: focusNode,
            maxLength: maxLength,
            maxLengthEnforcement: MaxLengthEnforcement.enforced,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: colorScheme.primary,
                ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: colorScheme.primary.withValues(alpha: AppOpacity.x60),
                  ),
              border: InputBorder.none,
              contentPadding: AppEdgeInsets.formField,
              counterText: '', // Hide default counter
            ),
            onChanged: onChanged,
          ),
          // Custom character counter positioned at bottom right
          Positioned(
            right: AppSpacing.md,
            bottom: AppSpacing.md,
            child: Text(
              '${controller.text.length}/$maxLength',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.primary.withValues(alpha: AppOpacity.x40),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}