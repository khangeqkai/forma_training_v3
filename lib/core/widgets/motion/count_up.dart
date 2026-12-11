import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'arrival.dart';

/// A number counting up to [text] the first time it shows on a page that is
/// coming alive ([ArrivalRun.isLive]). Every number in [text] counts from
/// zero at once, keeping its own format ("46.5", "2 h 14 min", "1,204",
/// "1:05"), so a tabular-figure style holds still while it counts. A new
/// value (a reload, a unit switch) shows at once.
///
/// [builder] draws the text shown at each step; `InsightValue`, `LeadValue`
/// and the duration text count through it, so card numbers count by
/// themselves.
class CountUp extends StatefulWidget {
  const CountUp(
      {super.key, required this.text, required this.builder, this.enabled = true});

  final String text;

  /// False for text whose digits are not an amount (a date, a time of day,
  /// an ordinal): it then never counts.
  final bool enabled;
  final Widget Function(BuildContext context, String shown) builder;

  @override
  State<CountUp> createState() => _CountUpState();
}

class _CountUpState extends State<CountUp> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: AppDurations.slow, value: 1);
  late final Animation<double> _curve =
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
  bool _decided = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_decided) return;
    _decided = true;
    if (widget.enabled &&
        !motionReduced(context) &&
        CountUpFormat.hasNumber(widget.text) &&
        ArrivalRun.of(context).isLive) {
      _controller.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(CountUp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) _controller.value = 1;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, _) => widget.builder(
        context,
        _controller.isCompleted
            ? widget.text
            : CountUpFormat.at(widget.text, _curve.value),
      ),
    );
  }
}

/// The numbers inside a text, scaled to a share of their value with their
/// format kept.
class CountUpFormat {
  const CountUpFormat._();

  /// A number: digits, optional thousands commas, optional decimals.
  static final RegExp _number = RegExp(r'\d{1,3}(?:,\d{3})+(?:\.\d+)?|\d+(?:\.\d+)?');

  static bool hasNumber(String text) => _number.hasMatch(text);

  /// [text] with each number at [share] (0 to 1) of its value.
  static String at(String text, double share) =>
      text.replaceAllMapped(_number, (match) => _scaled(match[0]!, share));

  static String _scaled(String number, double share) {
    final grouped = number.contains(',');
    final plain = number.replaceAll(',', '');
    final dot = plain.indexOf('.');
    final decimals = dot < 0 ? 0 : plain.length - dot - 1;
    final whole = dot < 0 ? plain : plain.substring(0, dot);
    final value = double.parse(plain) * share;
    var shown = value.toStringAsFixed(decimals);
    // Keep leading zeros ("05" in "1:05") so the text keeps its width
    if (whole.length > 1 && whole.startsWith('0')) {
      final shownWhole = shown.split('.').first.padLeft(whole.length, '0');
      shown = decimals == 0
          ? shownWhole
          : '$shownWhole.${shown.split('.').last}';
    }
    return grouped ? _group(shown) : shown;
  }

  static String _group(String number) {
    final parts = number.split('.');
    final digits = parts.first;
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return parts.length > 1 ? '$buffer.${parts.last}' : buffer.toString();
  }
}
