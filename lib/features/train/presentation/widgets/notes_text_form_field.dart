import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          TextFormField(
            controller: controller,
            focusNode: focusNode,
            maxLength: maxLength,
            maxLengthEnforcement: MaxLengthEnforcement.enforced,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: colorScheme.primary,
                  fontSize: 16,
                ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: colorScheme.primary.withValues(alpha: 0.6),
                    fontSize: 16,
                  ),
              border: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              counterText: '', // Hide default counter
            ),
            onChanged: onChanged,
          ),
          // Custom character counter positioned at bottom right
          Positioned(
            right: 20,
            bottom: 18,
            child: Text(
              '${controller.text.length}/$maxLength',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.primary.withValues(alpha: 0.4),
                    fontSize: 12,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}