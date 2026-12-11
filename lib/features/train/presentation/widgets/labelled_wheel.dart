import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_theme.dart';

/// A caption above a scroll wheel of [items].
///
/// The wheel owns its scroll controller, so a wheel that appears (another
/// layout of the sheet) starts on [initialIndex], the value the sheet holds
/// now.
class LabelledWheel extends StatefulWidget {
  const LabelledWheel({
    super.key,
    required this.label,
    required this.items,
    required this.initialIndex,
    required this.onChanged,
  });

  /// Wheel row height, on the 8-point grid.
  static const double itemExtent = 40;

  final String label;
  final List<String> items;
  final int initialIndex;
  final ValueChanged<int> onChanged;

  @override
  State<LabelledWheel> createState() => _LabelledWheelState();
}

class _LabelledWheelState extends State<LabelledWheel> {
  late final FixedExtentScrollController _controller =
      FixedExtentScrollController(initialItem: widget.initialIndex);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(
          widget.label,
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: AppOpacity.x70),
          ),
        ),
        Expanded(
          child: CupertinoPicker(
            scrollController: _controller,
            itemExtent: LabelledWheel.itemExtent,
            onSelectedItemChanged: (index) {
              HapticFeedback.selectionClick();
              widget.onChanged(index);
            },
            children: [
              for (final item in widget.items)
                Center(
                  child: Text(
                    item,
                    style: textTheme.bodyLarge
                        ?.copyWith(color: colorScheme.onSurface),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A label with − and + buttons around a value: whole steps, kept between
/// [min] and [max].
class StepperRow extends StatelessWidget {
  const StepperRow({
    super.key,
    required this.label,
    required this.valueText,
    required this.value,
    required this.step,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.lessLabel,
    required this.moreLabel,
  });

  /// Width of the value between the buttons.
  static const double _valueWidth = 64;

  final String label;
  final String valueText;
  final int value;
  final int step;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  /// Screen reader names of the buttons.
  final String lessLabel;
  final String moreLabel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return SizedBox(
      height: AppComponentHeights.buttonLarge,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style:
                  textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface),
            ),
          ),
          IconButton.outlined(
            tooltip: lessLabel,
            onPressed: value > min
                ? () => onChanged((value - step).clamp(min, max))
                : null,
            icon: const Icon(Icons.remove),
          ),
          SizedBox(
            width: _valueWidth,
            child: Text(
              valueText,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton.outlined(
            tooltip: moreLabel,
            onPressed: value < max
                ? () => onChanged((value + step).clamp(min, max))
                : null,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}
