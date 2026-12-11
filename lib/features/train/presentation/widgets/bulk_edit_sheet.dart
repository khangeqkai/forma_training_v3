import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../../domain/entities/repetition_entity.dart';
import '../../domain/services/repetition_batch.dart';
import '../train_strings.dart';
import 'labelled_wheel.dart';

/// Changes the hold, target or rest length of several reps at once, with the
/// same wheels as the rep sheet. Pops a [RepetitionEdit].
///
/// Only a wheel the user moves changes anything. When the selected reps
/// differ on a value, its wheel opens on "Mixed" and leaves them as they are
/// unless moved.
class BulkEditSheet extends StatefulWidget {
  const BulkEditSheet({
    super.key,
    required this.reps,
    required this.isPercentageMode,
  });

  /// The selected reps and rests.
  final List<RepetitionEntity> reps;
  final bool isPercentageMode;

  static const double _baseHeight = 400;
  static const double _hintHeight = 40;
  static const int _maxSeconds = 300;
  static const int _maxTarget = 200;

  @override
  State<BulkEditSheet> createState() => _BulkEditSheetState();
}

/// One wheel: whole values 1…[max]. When the selected values differ, or the
/// one they share is not on the wheel (62.5 %), a first item stands for
/// "leave as is".
class _WheelSpec {
  _WheelSpec(Iterable<double?> values, this.max, this.label)
      : current = _shared(values.toSet(), max),
        mixed = values.toSet().length > 1,
        keepLabel = _keepLabel(values.toSet(), max, label);

  final int max;
  final String Function(int) label;

  /// The value every selected rep shares, when it is on the wheel.
  final int? current;

  /// The first item's text, when the wheel has one.
  final String? keepLabel;

  /// The selected reps differ on this value.
  final bool mixed;

  static int? _shared(Set<double?> distinct, int max) {
    if (distinct.length != 1) return null;
    final v = distinct.single;
    if (v == null || v != v.roundToDouble() || v < 1 || v > max) return null;
    return v.round();
  }

  static String? _keepLabel(
      Set<double?> distinct, int max, String Function(int) label) {
    if (distinct.length > 1) return TrainStrings.mixed;
    if (_shared(distinct, max) != null) return null;
    // Nothing selected has this value: the wheel is not shown
    if (distinct.isEmpty) return null;
    final v = distinct.single;
    // No target yet (cleared by a kg ↔ % switch)
    if (v == null) return TrainStrings.restNone;
    // A shared value off the wheel: show it as it is stored.
    final whole = v.floor();
    final text = v == v.roundToDouble() ? '${v.round()}' : '$v';
    return label(whole).replaceFirst('$whole', text);
  }

  List<String> get items => [
        if (keepLabel != null) keepLabel!,
        for (var i = 1; i <= max; i++) label(i),
      ];

  int get initialIndex => keepLabel != null ? 0 : (current ?? 1) - 1;

  /// The value at [index]; null for "leave as is".
  int? valueAt(int index) {
    if (keepLabel != null) return index == 0 ? null : index;
    final value = index + 1;
    return value == current ? null : value;
  }
}

class _BulkEditSheetState extends State<BulkEditSheet> {
  late final List<RepetitionEntity> _work =
      widget.reps.where((r) => r.type != RepetitionType.rest).toList();
  late final List<RepetitionEntity> _rests =
      widget.reps.where((r) => r.type == RepetitionType.rest).toList();

  late final _WheelSpec _hold = _WheelSpec(
      _work.map((r) => r.durationSeconds.toDouble()),
      BulkEditSheet._maxSeconds,
      TrainStrings.seconds);
  late final _WheelSpec _target = _WheelSpec(
      _work.map((r) => r.targetLoad),
      BulkEditSheet._maxTarget,
      widget.isPercentageMode ? TrainStrings.percent : TrainStrings.kilograms);
  late final _WheelSpec _rest = _WheelSpec(
      _rests.map((r) => r.durationSeconds.toDouble()),
      BulkEditSheet._maxSeconds,
      TrainStrings.seconds);

  int? _newHold;
  int? _newTarget;
  int? _newRest;

  RepetitionEdit get _edit => RepetitionEdit(
        holdSeconds: _newHold,
        targetLoad: _newTarget?.toDouble(),
        restSeconds: _newRest,
      );

  bool get _anyMixed =>
      (_work.isNotEmpty && (_hold.mixed || _target.mixed)) ||
      (_rests.isNotEmpty && _rest.mixed);

  String get _what => TrainStrings.repsAndRests(_work.length, _rests.length);

  double _height(BuildContext context) {
    final height =
        BulkEditSheet._baseHeight + (_anyMixed ? BulkEditSheet._hintHeight : 0);
    final media = MediaQuery.of(context);
    return math.min(
        height, media.size.height - media.padding.vertical - AppSpacing.xl);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final pad = ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg);
    final gap = ResponsiveUtils.responsiveSpacing(context, AppSpacing.md);
    final edit = _edit;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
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
                  TrainStrings.editSelection(_what),
                  style: textTheme.titleLarge?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: gap),
                Expanded(
                  child: Row(
                    children: [
                      if (_work.isNotEmpty) ...[
                        Expanded(
                          child: LabelledWheel(
                            label: TrainStrings.holdWheel,
                            items: _hold.items,
                            initialIndex: _hold.initialIndex,
                            onChanged: (i) =>
                                setState(() => _newHold = _hold.valueAt(i)),
                          ),
                        ),
                        Expanded(
                          child: LabelledWheel(
                            label: widget.isPercentageMode
                                ? TrainStrings.targetPercentWheel
                                : TrainStrings.targetKgWheel,
                            items: _target.items,
                            initialIndex: _target.initialIndex,
                            onChanged: (i) =>
                                setState(() => _newTarget = _target.valueAt(i)),
                          ),
                        ),
                      ],
                      if (_rests.isNotEmpty)
                        Expanded(
                          child: LabelledWheel(
                            label: TrainStrings.restWheel,
                            items: _rest.items,
                            initialIndex: _rest.initialIndex,
                            onChanged: (i) =>
                                setState(() => _newRest = _rest.valueAt(i)),
                          ),
                        ),
                    ],
                  ),
                ),
                if (_anyMixed)
                  SizedBox(
                    height: BulkEditSheet._hintHeight,
                    child: Text(
                      TrainStrings.mixedHint,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface
                            .withValues(alpha: AppOpacity.x70),
                      ),
                    ),
                  ),
                SizedBox(height: gap),
                FilledButton(
                  onPressed: edit.changesNothing
                      ? null
                      : () => Navigator.of(context).pop(edit),
                  child: Text(edit.changesNothing
                      ? TrainStrings.moveAWheel
                      : TrainStrings.changeSelection(_what)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
