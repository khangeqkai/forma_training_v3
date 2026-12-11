import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/services/repetition_batch.dart';
import '../../domain/services/training_configuration_editor_service.dart';
import '../train_strings.dart';
import 'labelled_wheel.dart';

/// What the sheet returns when editing a rep: its new numbers.
class RepetitionChoice {
  final int durationSeconds;

  /// The target in the workout's unit (% or kg); null for a rest.
  final double? targetLoad;

  const RepetitionChoice({required this.durationSeconds, this.targetLoad});
}

/// One sheet to add or edit reps: Left, Right or Rest, then the hold time and
/// the target on labelled wheels. A rest has no target.
///
/// Adding opens on the workout's last numbers and the other hand, and can add
/// several reps at once: an order (one hand only, switching hands each rep, or
/// one hand then the other), how many reps on each hand, and a rest between.
/// It opens on one hand, one rep, so a plain add is one tap. In kg each hand
/// has its own target (hands differ in strength); a % target is of each
/// hand's own max, so one wheel serves both.
///
/// Editing keeps the rep's kind (the editor changes only its numbers), so the
/// kind selector and "How many" are shown only when adding.
class RepetitionSheet extends StatefulWidget {
  /// Pops the new reps (`List<RepetitionEntity>`).
  const RepetitionSheet.add({
    super.key,
    required this.isPercentageMode,
    required NextRepStart this.start,
  }) : editing = null;

  /// Pops a [RepetitionChoice].
  const RepetitionSheet.edit({
    super.key,
    required this.isPercentageMode,
    required Repetition this.editing,
  }) : start = null;

  final bool isPercentageMode;
  final NextRepStart? start;
  final Repetition? editing;

  // Sheet height without the rows for adding reps, and those rows, on the
  // 8-point grid. The order choices take up to two lines of chips.
  static const double _baseHeight = 440;
  static const double _rowHeight = AppComponentHeights.buttonLarge;
  static const double _orderChoiceHeight = 104;
  static const double _orderLineHeight = 24;

  // Wheel ranges: 1–300 s hold, 1–200 % or kg target; up to 30 reps per hand
  // at once.
  static const int _maxSeconds = 300;
  static const int _maxTarget = 200;
  static const int _maxCount = 30;
  static const int _restStep = 5;

  // Where the wheels start when the workout has nothing to take them from:
  // a wheel position only, nothing is stored until the user taps the button.
  static const int _firstHold = 5;
  static const int _firstPercent = 50;
  static const int _firstKg = 1;

  @override
  State<RepetitionSheet> createState() => _RepetitionSheetState();
}

class _RepetitionSheetState extends State<RepetitionSheet> {
  late RepetitionType _type;
  late int _seconds;
  late int _percent;
  late int _leftKg;
  late int _rightKg;
  int _count = 1;
  RepOrder _handOrder = RepOrder.sameHand;
  late int _restBetween;

  /// Set once the user moves the target wheel. Until then an edited rep
  /// keeps its stored target exactly (it may be 62.5, or off the wheel).
  bool _targetMoved = false;

  bool get _adding => widget.editing == null;
  bool get _isRest => _type == RepetitionType.rest;
  /// Adding a work rep: the order and the count per hand are offered.
  bool get _choosesOrder => _adding && !_isRest;

  /// The run is more than one rep, so it has rests between and a summary.
  bool get _several =>
      _choosesOrder && (_count > 1 || _handOrder != RepOrder.sameHand);

  /// An edited work rep with no target (cleared by a kg ↔ % switch) gets
  /// one only when the user moves the wheel: the wheel's starting place is
  /// never saved as a target.
  bool get _needsTarget =>
      !_adding &&
      !_isRest &&
      widget.editing!.targetLoad == null &&
      !_targetMoved;
  bool get _perHandKg => !widget.isPercentageMode && _run.usesBothHands;

  static int _wheelValue(double? value, int first) =>
      (value?.round() ?? first).clamp(1, RepetitionSheet._maxTarget);

  @override
  void initState() {
    super.initState();
    final editing = widget.editing;
    if (editing != null) {
      _type = editing.type;
      _seconds = editing.durationSeconds;
      final target = editing.targetLoad;
      _percent = _wheelValue(target, RepetitionSheet._firstPercent);
      _leftKg = _wheelValue(target, RepetitionSheet._firstKg);
      _rightKg = _leftKg;
      _restBetween = 0;
      return;
    }
    final start = widget.start!;
    _type = start.hand;
    _seconds = start.holdSeconds ?? RepetitionSheet._firstHold;
    final sameHand = start.hand == RepetitionType.left
        ? start.leftTarget ?? start.rightTarget
        : start.rightTarget ?? start.leftTarget;
    _percent = _wheelValue(sameHand, RepetitionSheet._firstPercent);
    _leftKg = _wheelValue(
        start.leftTarget ?? start.rightTarget, RepetitionSheet._firstKg);
    _rightKg = _wheelValue(
        start.rightTarget ?? start.leftTarget, RepetitionSheet._firstKg);
    _restBetween = start.restBetweenSeconds ?? 0;
  }

  int _kgFor(RepetitionType hand) =>
      hand == RepetitionType.left ? _leftKg : _rightKg;

  void _setKg(RepetitionType hand, int kg) => setState(() {
        _targetMoved = true;
        if (hand == RepetitionType.left) {
          _leftKg = kg;
        } else {
          _rightKg = kg;
        }
      });

  RepetitionRun get _run => RepetitionRun(
        firstHand: _type,
        repsPerHand: _choosesOrder ? _count : 1,
        order: _handOrder,
        holdSeconds: _seconds,
        leftTarget: (widget.isPercentageMode ? _percent : _leftKg).toDouble(),
        rightTarget: (widget.isPercentageMode ? _percent : _rightKg).toDouble(),
        restBetweenSeconds: _several ? _restBetween : 0,
        restFirst: widget.start?.setEndsWithRep ?? false,
      );

  void _confirm() {
    final editing = widget.editing;
    if (editing != null) {
      Navigator.of(context).pop(RepetitionChoice(
        durationSeconds: _seconds,
        targetLoad: _isRest ? null : _editedTarget(editing),
      ));
      return;
    }
    if (_isRest) {
      Navigator.of(context).pop(<RepetitionEntity>[
        RepetitionEntity(
          id: TrainingConfigurationEditorService.newRepId(),
          type: RepetitionType.rest,
          durationSeconds: _seconds,
        ),
      ]);
      return;
    }
    Navigator.of(context)
        .pop(_run.build(TrainingConfigurationEditorService.newRepId));
  }

  double _editedTarget(Repetition editing) {
    final stored = editing.targetLoad;
    if (stored != null && !_targetMoved) return stored;
    return (widget.isPercentageMode ? _percent : _kgFor(_type)).toDouble();
  }

  String get _title {
    if (_adding) return TrainStrings.addRep;
    return switch (_type) {
      RepetitionType.left => TrainStrings.editLeftRep,
      RepetitionType.right => TrainStrings.editRightRep,
      RepetitionType.rest => TrainStrings.editRest,
    };
  }

  String get _buttonLabel {
    if (_needsTarget) return TrainStrings.chooseTarget;
    if (!_adding) return TrainStrings.saveRep;
    if (_isRest) return TrainStrings.addRest;
    if (!_several) return TrainStrings.addRep;
    final run = _run;
    return TrainStrings.addReps(run.repCount, run.restCount);
  }

  /// "3 left, then 3 right · 25 s rest between": in numbers, so it stays
  /// short at any count.
  String get _summary {
    final isLeft = _type == RepetitionType.left;
    final first =
        isLeft ? TrainStrings.leftHandLabel : TrainStrings.rightHandLabel;
    final other =
        isLeft ? TrainStrings.rightHandLabel : TrainStrings.leftHandLabel;
    final reps = switch (_handOrder) {
      RepOrder.sameHand => TrainStrings.runOneHand(_count, first),
      RepOrder.alternate => TrainStrings.runAlternate(_count),
      RepOrder.oneHandThenOther =>
        TrainStrings.runOneThenOther(_count, first, other),
    };
    return TrainStrings.runSummary(reps, _restBetween);
  }

  double _height(BuildContext context) {
    var height = RepetitionSheet._baseHeight;
    if (_choosesOrder) {
      height += RepetitionSheet._orderChoiceHeight + RepetitionSheet._rowHeight;
    }
    if (_several) {
      height += RepetitionSheet._rowHeight + RepetitionSheet._orderLineHeight;
    }
    final media = MediaQuery.of(context);
    final room = media.size.height - media.padding.vertical - AppSpacing.xl;
    return math.min(height, room);
  }

  List<String> _items(String Function(int value) label, int count) =>
      [for (var i = 1; i <= count; i++) label(i)];

  List<Widget> _wheels() {
    final targetItems = _items(
        widget.isPercentageMode ? TrainStrings.percent : TrainStrings.kilograms,
        RepetitionSheet._maxTarget);
    Widget kgWheel(RepetitionType hand, String label) => LabelledWheel(
          key: ValueKey('kg-${hand.name}-$label'),
          label: label,
          items: targetItems,
          initialIndex: _kgFor(hand) - 1,
          onChanged: (i) => _setKg(hand, i + 1),
        );
    return [
      LabelledWheel(
        key: const ValueKey('seconds'),
        label: _isRest ? TrainStrings.restWheel : TrainStrings.holdWheel,
        items: _items(TrainStrings.seconds, RepetitionSheet._maxSeconds),
        initialIndex: (_seconds - 1).clamp(0, RepetitionSheet._maxSeconds - 1),
        onChanged: (i) => setState(() => _seconds = i + 1),
      ),
      if (!_isRest && widget.isPercentageMode)
        LabelledWheel(
          key: const ValueKey('percent'),
          label: TrainStrings.targetPercentWheel,
          items: targetItems,
          initialIndex: _percent - 1,
          onChanged: (i) => setState(() {
            _percent = i + 1;
            _targetMoved = true;
          }),
        ),
      if (!_isRest && !widget.isPercentageMode && _perHandKg) ...[
        kgWheel(RepetitionType.left, TrainStrings.targetLeftKgWheel),
        kgWheel(RepetitionType.right, TrainStrings.targetRightKgWheel),
      ],
      if (!_isRest && !widget.isPercentageMode && !_perHandKg)
        kgWheel(_type, TrainStrings.targetKgWheel),
    ];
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
        height: _height(context),
        // Chips, buttons and the switch need a Material; a Cupertino popup
        // has none.
        child: Material(
          type: MaterialType.transparency,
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
                if (_adding) ...[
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
                      for (final wheel in _wheels()) Expanded(child: wheel),
                    ],
                  ),
                ),
                if (_choosesOrder)
                  _OrderSelector(
                    firstHand: _type,
                    selected: _handOrder,
                    onSelected: (order) => setState(() => _handOrder = order),
                  ),
                if (_several) ...[
                  StepperRow(
                    label: TrainStrings.restBetween,
                    valueText: _restBetween == 0
                        ? TrainStrings.restNone
                        : TrainStrings.duration(_restBetween),
                    value: _restBetween,
                    step: RepetitionSheet._restStep,
                    min: 0,
                    max: RepetitionSheet._maxSeconds,
                    lessLabel: TrainStrings.shorterRest,
                    moreLabel: TrainStrings.longerRest,
                    onChanged: (v) => setState(() => _restBetween = v),
                  ),
                  SizedBox(
                    height: RepetitionSheet._orderLineHeight,
                    child: Text(
                      _summary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface
                            .withValues(alpha: AppOpacity.x70),
                      ),
                    ),
                  ),
                ],
                // Last before the button: the rows for several reps appear
                // above it, so its + stays under the finger.
                if (_choosesOrder)
                  StepperRow(
                    label: _handOrder == RepOrder.sameHand
                        ? TrainStrings.reps
                        : TrainStrings.repsPerHand,
                    valueText: '$_count',
                    value: _count,
                    step: 1,
                    min: 1,
                    max: RepetitionSheet._maxCount,
                    lessLabel: TrainStrings.fewer,
                    moreLabel: TrainStrings.more,
                    onChanged: (v) => setState(() => _count = v),
                  ),
                SizedBox(height: gap),
                FilledButton(
                  onPressed: _needsTarget ? null : _confirm,
                  child: Text(_buttonLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The order of the hands when adding reps, as theme chips named from the
/// hand the run starts on: "Left only", "Switch each rep", "Left, then
/// right".
class _OrderSelector extends StatelessWidget {
  final RepetitionType firstHand;
  final RepOrder selected;
  final ValueChanged<RepOrder> onSelected;

  const _OrderSelector({
    required this.firstHand,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isLeft = firstHand == RepetitionType.left;
    final first =
        isLeft ? TrainStrings.leftHandLabel : TrainStrings.rightHandLabel;
    final other =
        isLeft ? TrainStrings.rightHandLabel : TrainStrings.leftHandLabel;
    final options = [
      (RepOrder.sameHand, TrainStrings.orderSameHand(first)),
      (RepOrder.alternate, TrainStrings.orderAlternate),
      (RepOrder.oneHandThenOther, TrainStrings.orderOneThenOther(first, other)),
    ];
    final spacing = ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm);
    return Semantics(
      label: TrainStrings.repOrder,
      container: true,
      child: Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: [
          for (final (order, label) in options)
            ChoiceChip(
              label: Text(label),
              selected: order == selected,
              showCheckmark: false,
              onSelected: (_) => onSelected(order),
            ),
        ],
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
