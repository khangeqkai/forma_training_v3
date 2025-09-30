import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/component_heights.dart';
import '../../../../core/constants/app_strings.dart';
import '../controllers/auth_controller.dart';

class OtpField extends ConsumerWidget {
  const OtpField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.index,
    required this.onChanged,
    required this.onBackspace,
    required this.onTap,
    required this.onEditingComplete,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final int index;
  final Function(int index, String value) onChanged;
  final Function(int index) onBackspace;
  final VoidCallback onTap;
  final VoidCallback onEditingComplete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final hasFocus = focusNode.hasFocus;
    final hasValue = controller.text.isNotEmpty;

    return Expanded(
      child: Container(
        height: AppComponentHeights.inputFieldLarge,
        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: Focus(
          onKeyEvent: (FocusNode node, KeyEvent event) {
            if (event is KeyDownEvent &&
                event.logicalKey == LogicalKeyboardKey.backspace) {
              return _handleBackspaceKey();
            }
            return KeyEventResult.ignored;
          },
          child: TextFormField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 1,
            enabled: !authState.isLoading,
            textInputAction:
                index == 5 ? TextInputAction.done : TextInputAction.next,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: authState.isLoading
                      ? Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.5)
                      : Theme.of(context).colorScheme.primary,
                ),
            decoration: InputDecoration(
              counterText: '',
              border: OutlineInputBorder(
                borderRadius: AppBorderRadii.medium,
                borderSide: BorderSide(
                  color: hasValue
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.3),
                  width: hasValue ? 2 : 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppBorderRadii.medium,
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                  width: 2,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppBorderRadii.medium,
                borderSide: BorderSide(
                  color: hasValue
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.3),
                  width: hasValue ? 2 : 1,
                ),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: AppBorderRadii.medium,
                borderSide: BorderSide(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: AppBorderRadii.medium,
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  width: 2,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: AppBorderRadii.medium,
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.sm,
              ),
              fillColor: _getFillColor(
                  context, hasFocus, hasValue, authState.isLoading),
              filled: true, // Always fill to match Figma design
              semanticCounterText: AppStrings.otpFieldAccessibility,
            ),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (value) => onChanged(index, value),
            onTap: onTap,
            onEditingComplete: onEditingComplete,
            onTapOutside: (event) {
              FocusScope.of(context).unfocus();
            },
          ),
        ),
      ),
    );
  }

  KeyEventResult _handleBackspaceKey() {
    // If field is empty, move to previous field and clear it
    if (controller.text.isEmpty && index > 0) {
      onBackspace(index);
      return KeyEventResult.handled;
    }
    // If field has value, let default behavior clear it
    // Then immediately check if we should move back
    if (controller.text.isNotEmpty) {
      // Schedule focus change after the text is cleared
      Future.microtask(() {
        if (controller.text.isEmpty && index > 0) {
          onBackspace(index);
        }
      });
    }
    return KeyEventResult.ignored;
  }

  Color? _getFillColor(
      BuildContext context, bool hasFocus, bool hasValue, bool isLoading) {
    // Use auth theme colors for input fill
    if (isLoading) {
      return Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.3);
    }

    if (hasFocus) {
      return Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.4);
    }

    if (hasValue) {
      return Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.4);
    }

    // Default state
    return Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.25);
  }
}
