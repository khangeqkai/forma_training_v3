import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../../domain/entities/repetition_entity.dart';
import '../train_strings.dart';

/// What the rep sheet returns: the kind of rep and its numbers.
class RepetitionChoice {
  final RepetitionType type;
  final int durationSeconds;

  /// The target in the workout's unit (% or kg); null for a rest.
  final double? targetLoad;

  const RepetitionChoice({
    required this.type,
    required this.durationSeconds,
    this.targetLoad,
  });
}

/// One sheet to add or edit a rep: Left, Right or Rest, then the hold time
/// and the target on labelled wheels. A rest has no target.
///
/// Editing keeps the rep's kind (the editor changes only its numbers), so
/// the kind selector is shown only when adding.
class RepetitionSheet extends StatefulWidget {
  final bool isPercentageMode;

  /// The rep being edited; null to add a new one.
  final Repetition? editing;

  const RepetitionSheet({
    super.key,
    required this.isPercentageMode,
    this.editing,
  });

  // Wheel row height and sheet height, on the 8-point grid.
  static const double _wheelItemExtent = 40;
  static const double _sheetHeight = 440;

  // Wheel ranges: 1–300 s hold, 1–200 % or kg target.
  static const int _maxSeconds = 300;
  static const int _maxTarget = 200;

  @override
  State<RepetitionSheet> createState() => _RepetitionSheetState();
}

class _RepetitionSheetState extends State<RepetitionSheet> {
  late RepetitionType _type;
  late int _seconds;
  late int _target;

  /// Set once the user moves the target wheel. Until then an edited rep
  /// keeps its stored target exactly (it may be 62.5, or off the wheel).
  bool _targetMoved = false;
  late final FixedExtentScrollController _secondsController;
  late final FixedExtentScrollController _targetController;

  @override
  void initState() {
    super.initState();
    final editing = widget.editing;
    _type = editing?.type ?? RepetitionType.left;
    // Where the wheels start, not a saved value: nothing is stored until the
    // user taps the button. An edited rep opens on its own numbers.
    _seconds = editing?.durationSeconds ?? 5;
    _target = (editing?.targetLoad ?? (widget.isPercentageMode ? 50 : 1))
        .round()
        .clamp(1, RepetitionSheet._maxTarget);
    _secondsController = FixedExtentScrollController(
        initialItem: (_seconds - 1).clamp(0, RepetitionSheet._maxSeconds - 1));
    _targetController = FixedExtentScrollController(initialItem: _target - 1);
  }

  @override
  void dispose() {
    _secondsController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  bool get _isRest => _type == RepetitionType.rest;

  void _confirm() {
    Navigator.of(context).pop(RepetitionChoice(
      type: _type,
      durationSeconds: _seconds,
      targetLoad: _isRest ? null : _chosenTarget,
    ));
  }

  double get _chosenTarget {
    final stored = widget.editing?.targetLoad;
    if (stored != null && !_targetMoved) return stored;
    return _target.toDouble();
  }

  String get _title {
    if (widget.editing == null) return TrainStrings.addRep;
    return switch (_type) {
      RepetitionType.left => TrainStrings.editLeftRep,
      RepetitionType.right => TrainStrings.editRightRep,
      RepetitionType.rest => TrainStrings.editRest,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final pad = ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg);
    final gap = ResponsiveUtils.responsiveSpacing(context, AppSpacing.md);

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: GlassPanel(
        style: GlassPanelStyle.sheet,
        height: RepetitionSheet._sheetHeight,
        child: Padding(
          padding: EdgeInsets.all(pad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _title,
                style: textTheme.titleLarge?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (widget.editing == null) ...[
                SizedBox(height: gap),
                _TypeSelector(
                  selected: _type,
                  onSelected: (type) => setState(() => _type = type),
                ),
              ],
              SizedBox(height: gap),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: _LabelledWheel(
                        label: _isRest
                            ? TrainStrings.restWheel
                            : TrainStrings.holdWheel,
                        controller: _secondsController,
                        count: RepetitionSheet._maxSeconds,
                        itemLabel: (i) => TrainStrings.seconds(i + 1),
                        onChanged: (i) => setState(() => _seconds = i + 1),
                      ),
                    ),
                    if (!_isRest)
                      Expanded(
                        child: _LabelledWheel(
                          label: widget.isPercentageMode
                              ? TrainStrings.targetPercentWheel
                              : TrainStrings.targetKgWheel,
                          controller: _targetController,
                          count: RepetitionSheet._maxTarget,
                          itemLabel: (i) => widget.isPercentageMode
                              ? TrainStrings.percent(i + 1)
                              : TrainStrings.kilograms(i + 1),
                          onChanged: (i) => setState(() {
                            _target = i + 1;
                            _targetMoved = true;
                          }),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: gap),
              FilledButton(
                onPressed: _confirm,
                child: Text(widget.editing == null
                    ? TrainStrings.addRep
                    : TrainStrings.saveRep),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Left, Right or Rest as theme chips (selected is gold).
class _TypeSelector extends StatelessWidget {
  final RepetitionType selected;
  final ValueChanged<RepetitionType> onSelected;

  const _TypeSelector({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    const options = [
      (RepetitionType.left, TrainStrings.leftHandLabel),
      (RepetitionType.right, TrainStrings.rightHandLabel),
      (RepetitionType.rest, TrainStrings.restLabel),
    ];
    return Wrap(
      spacing: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
      children: [
        for (final (type, label) in options)
          ChoiceChip(
            label: Text(label),
            selected: type == selected,
            showCheckmark: false,
            onSelected: (_) => onSelected(type),
          ),
      ],
    );
  }
}

/// A caption above a scroll wheel.
class _LabelledWheel extends StatelessWidget {
  final String label;
  final FixedExtentScrollController controller;
  final int count;
  final String Function(int index) itemLabel;
  final ValueChanged<int> onChanged;

  const _LabelledWheel({
    required this.label,
    required this.controller,
    required this.count,
    required this.itemLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: AppOpacity.x70),
          ),
        ),
        Expanded(
          child: CupertinoPicker(
            scrollController: controller,
            itemExtent: RepetitionSheet._wheelItemExtent,
            onSelectedItemChanged: (index) {
              HapticFeedback.selectionClick();
              onChanged(index);
            },
            children: [
              for (var i = 0; i < count; i++)
                Center(
                  child: Text(
                    itemLabel(i),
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
