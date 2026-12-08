import 'package:flutter/material.dart';
import '../../../../core/widgets/form_field_surface.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';

class OnboardingFormField extends StatelessWidget {
  final String hint;
  final String? value;
  final VoidCallback? onTap;
  final Widget? child;

  const OnboardingFormField({
    super.key,
    required this.hint,
    this.value,
    this.onTap,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasValue = value != null && value!.isNotEmpty;

    // If child is provided, use it as is
    if (child != null) {
      return child!;
    }

    // Otherwise, create a tappable field
    return FormFieldSurface(
      onTap: onTap,
      child: Text(
        hasValue ? value! : hint,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: hasValue
                  ? colorScheme.primary
                  : colorScheme.primary.withValues(alpha: 0.6),
              fontSize: GridTypography.size16,
              height: GridTypography.height16,
            ),
      ),
    );
  }
}

class OnboardingTextFormField extends StatelessWidget {
  final String hint;
  final TextEditingController controller;
  final FocusNode focusNode;
  final Function(String)? onChanged;
  final TextCapitalization textCapitalization;

  const OnboardingTextFormField({
    super.key,
    required this.hint,
    required this.controller,
    required this.focusNode,
    this.onChanged,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return FormFieldSurface(
      fixedHeight: false,
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        textCapitalization: textCapitalization,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: colorScheme.primary,
              fontSize: GridTypography.size16,
              height: GridTypography.height16,
            ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: colorScheme.primary.withValues(alpha: 0.6),
                fontSize: GridTypography.size16,
                height: GridTypography.height16,
              ),
          border: InputBorder.none,
          contentPadding: AppEdgeInsets.formField,
        ),
        onChanged: onChanged,
      ),
    );
  }
}
