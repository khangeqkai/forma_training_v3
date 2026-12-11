import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// A page coming alive when it opens: its cards arrive one after another,
/// numbers count up and charts grow in, for a short while after the first of
/// them is built. After that ([liveFor]) everything shows at once: a list
/// scrolled back up, a reload or a value that changes never replays.
///
/// Every pushed page has its own run, started by the first card it builds.
/// The main tabs are rebuilt on each switch, so each wraps itself in an
/// [ArrivalScope] with an app-wide id: a tab comes alive the first time it
/// shows in an app run, never again. Pop-ups (dialogs, sheets) already move
/// in as a whole, so nothing inside them arrives on its own.
///
/// With the system's reduce motion setting on nothing moves.
class ArrivalRun {
  ArrivalRun._({required this.still});

  /// How long a run stays live after its first arrival. Long enough for
  /// local data to load, short enough that later builds (scrolling, a card
  /// shown late) don't animate.
  static const Duration liveFor = Duration(seconds: 3);

  /// The most cards that wait their turn: a long list doesn't keep the
  /// bottom cards waiting.
  static const int _staggeredCards = 6;

  /// A run that never animates (inside pop-ups, and outside any route).
  static final ArrivalRun _still = ArrivalRun._(still: true);

  /// Runs of the main tabs, by tab, for the whole app run.
  static final Map<String, ArrivalRun> _appRuns = {};

  /// Runs of pushed pages, one per route.
  static final Expando<ArrivalRun> _routeRuns = Expando('ArrivalRun');

  final bool still;
  final Stopwatch _clock = Stopwatch();
  int _cards = 0;

  /// The run the widget at [context] belongs to.
  static ArrivalRun of(BuildContext context) {
    final scoped =
        context.dependOnInheritedWidgetOfExactType<_ArrivalRunScope>()?.run;
    if (scoped != null) return scoped;
    final route = ModalRoute.of(context);
    if (route == null || route is PopupRoute) return _still;
    return _routeRuns[route] ??= ArrivalRun._(still: false);
  }

  /// Whether something built now may animate in. The first call starts the
  /// run's clock.
  bool get isLive {
    if (still) return false;
    if (!_clock.isRunning) _clock.start();
    return _clock.elapsed < liveFor;
  }

  /// When a card built now should start arriving, or null when it shows at
  /// once. Cards built together (top to bottom) get their turns
  /// [AppDurations.stagger] apart; a card built later goes straight away.
  Duration? nextCardDelay() {
    if (!isLive) return null;
    final turn = _cards < _staggeredCards ? _cards : _staggeredCards;
    _cards++;
    final due = AppDurations.stagger * turn - _clock.elapsed;
    return due.isNegative ? Duration.zero : due;
  }
}

/// Gives the subtree its own [ArrivalRun], kept for the whole app run under
/// [id]. Used by the main tabs, which are rebuilt on every switch but should
/// come alive only the first time they show.
class ArrivalScope extends StatelessWidget {
  const ArrivalScope({super.key, required this.id, required this.child});

  final String id;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final run =
        ArrivalRun._appRuns[id] ??= ArrivalRun._(still: false);
    return _ArrivalRunScope(run: run, child: child);
  }
}

class _ArrivalRunScope extends InheritedWidget {
  const _ArrivalRunScope({required this.run, required super.child});

  final ArrivalRun run;

  @override
  bool updateShouldNotify(_ArrivalRunScope oldWidget) => run != oldWidget.run;
}

/// Whether the system asks for no motion.
bool motionReduced(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// A card arriving: it fades in while rising [_rise] into place, in its turn
/// among the cards of its page ([ArrivalRun.nextCardDelay]). `GlassCard`
/// arrives by itself, so every card, list group and notice does; a card
/// inside an arriving card comes with it.
///
/// A surface that blurs what is behind it can't fade as a whole (a backdrop
/// blur under a fading layer loses its backdrop): it takes the progress
/// through [Arrive.builder] and fades its fill and content itself.
class Arrive extends StatefulWidget {
  const Arrive({super.key, required Widget this.child}) : builder = null;

  /// [builder] gets the arrival's progress, 0 to 1, and is placed at its
  /// rising position; it draws its own fade.
  const Arrive.builder({super.key, required this.builder}) : child = null;

  /// The distance a card rises as it arrives.
  static const double _rise = AppSpacing.sm;

  final Widget? child;
  final Widget Function(BuildContext context, double progress)? builder;

  @override
  State<Arrive> createState() => _ArriveState();
}

class _ArriveState extends State<Arrive> with SingleTickerProviderStateMixin {
  /// Only a card that arrives has one; the others show at once.
  AnimationController? _controller;
  Animation<double> _curve = const AlwaysStoppedAnimation(1);
  bool _decided = false;
  bool _insideArrival = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_decided) return;
    _decided = true;
    _insideArrival =
        context.dependOnInheritedWidgetOfExactType<_InsideArrival>() != null;
    final delay = _insideArrival || motionReduced(context)
        ? null
        : ArrivalRun.of(context).nextCardDelay();
    if (delay == null) return;
    // The wait for its turn is the start of its own animation: no timer is
    // left running if the page closes first
    final total = delay + AppDurations.medium;
    final controller =
        _controller = AnimationController(vsync: this, duration: total);
    _curve = CurvedAnimation(
      parent: controller,
      curve: Interval(
        delay.inMicroseconds / total.inMicroseconds,
        1,
        curve: Easing.emphasizedDecelerate,
      ),
    );
    controller.forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final builder = widget.builder;
    if (builder != null) {
      return _InsideArrival(
        child: AnimatedBuilder(
          animation: _curve,
          builder: (context, _) => _risen(builder(context, _curve.value)),
        ),
      );
    }
    final child = _InsideArrival(child: widget.child!);
    if (_insideArrival) return child;
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, child) =>
          Opacity(opacity: _curve.value, child: _risen(child!)),
      child: child,
    );
  }

  Widget _risen(Widget child) => Transform.translate(
        offset: Offset(0, Arrive._rise * (1 - _curve.value)),
        child: child,
      );
}

class _InsideArrival extends InheritedWidget {
  const _InsideArrival({required super.child});

  @override
  bool updateShouldNotify(_InsideArrival oldWidget) => false;
}
