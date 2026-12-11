import '../entities/repetition_entity.dart';
import '../entities/set_entity.dart';

/// The order of the hands in a run of reps.
enum RepOrder {
  /// L R L R: the hand changes every rep.
  alternate,

  /// L L L R R R: the first hand's reps, then the other hand's.
  oneHandThenOther,

  /// L L L L: every rep on the first hand.
  sameHand,
}

/// Work reps added from one rep sheet: [repsPerHand] reps on each hand the
/// run trains, starting on [firstHand], in [order], with a rest of
/// [restBetweenSeconds] between two reps (0 adds none).
///
/// Both hands get the same number of reps: "Left, then right" with 3 is
/// L L L R R R, and with 1 it is L R.
class RepetitionRun {
  const RepetitionRun({
    required this.firstHand,
    required this.repsPerHand,
    required this.order,
    required this.holdSeconds,
    required this.leftTarget,
    required this.rightTarget,
    required this.restBetweenSeconds,
    this.restFirst = false,
  });

  final RepetitionType firstHand;
  final int repsPerHand;
  final RepOrder order;
  final int holdSeconds;

  /// Each hand's target in the workout's unit. A hand the run trains must
  /// have one.
  final double? leftTarget;
  final double? rightTarget;
  final int restBetweenSeconds;

  /// Start with a rest too: the run follows a rep in its set, so that join
  /// gets the same rest as the others.
  final bool restFirst;

  /// Whether the run trains both hands.
  bool get usesBothHands => order != RepOrder.sameHand;

  /// The work reps the run adds, over both hands.
  int get repCount => usesBothHands ? repsPerHand * 2 : repsPerHand;

  /// The rests the run adds.
  int get restCount =>
      restBetweenSeconds > 0 ? repCount - 1 + (restFirst ? 1 : 0) : 0;

  /// The hand of the rep at [index] (0-based).
  RepetitionType handAt(int index) {
    final onFirstHand = switch (order) {
      RepOrder.alternate => index.isEven,
      RepOrder.oneHandThenOther => index < repsPerHand,
      RepOrder.sameHand => true,
    };
    if (onFirstHand) return firstHand;
    return firstHand == RepetitionType.left
        ? RepetitionType.right
        : RepetitionType.left;
  }

  /// The reps and rests in playing order, each with an id from [newId].
  List<RepetitionEntity> build(String Function() newId) {
    if (firstHand == RepetitionType.rest) {
      throw ArgumentError('A run of reps starts on a hand, not a rest');
    }
    if (repsPerHand < 1) {
      throw ArgumentError('A run has at least one rep per hand');
    }
    final reps = <RepetitionEntity>[];
    for (var i = 0; i < repCount; i++) {
      if ((i > 0 || restFirst) && restBetweenSeconds > 0) {
        reps.add(RepetitionEntity(
          id: newId(),
          type: RepetitionType.rest,
          durationSeconds: restBetweenSeconds,
        ));
      }
      final hand = handAt(i);
      final target = hand == RepetitionType.left ? leftTarget : rightTarget;
      if (target == null) {
        throw ArgumentError('No target for the ${hand.name} hand');
      }
      reps.add(RepetitionEntity(
        id: newId(),
        type: hand,
        durationSeconds: holdSeconds,
        targetLoad: target,
      ));
    }
    return reps;
  }
}

/// Where the rep sheet's wheels start for the next rep of a set, taken from
/// the reps already in the workout. A value is null when the workout has
/// nothing to take it from.
class NextRepStart {
  const NextRepStart({
    required this.hand,
    this.holdSeconds,
    this.leftTarget,
    this.rightTarget,
    this.restBetweenSeconds,
    this.setEndsWithRep = false,
  });

  /// The other hand from the set's last rep; left in a set with none.
  final RepetitionType hand;
  final int? holdSeconds;
  final double? leftTarget;
  final double? rightTarget;

  /// The last rest that sits between two reps.
  final int? restBetweenSeconds;

  /// The set's last item is a work rep (not a rest).
  final bool setEndsWithRep;

  factory NextRepStart.forSet(List<SetEntity> sets, String setId) {
    final set = sets.firstWhere((s) => s.id == setId);
    final setWork =
        set.repetitions.where((r) => r.type != RepetitionType.rest).toList();
    final hand = setWork.isEmpty || setWork.last.type == RepetitionType.right
        ? RepetitionType.left
        : RepetitionType.right;

    // The workout up to the end of this set, so its own reps count last.
    final setIndex = sets.indexOf(set);
    final upToSet = sets.take(setIndex + 1).toList();
    final all = upToSet.expand((s) => s.repetitions).toList();
    final work = all.where((r) => r.type != RepetitionType.rest).toList();

    RepetitionEntity? lastOf(RepetitionType type) =>
        work.where((r) => r.type == type).lastOrNull;

    int? restBetween;
    for (final s in upToSet) {
      final reps = s.repetitions;
      for (var i = 1; i < reps.length - 1; i++) {
        if (reps[i].type == RepetitionType.rest &&
            reps[i - 1].type != RepetitionType.rest &&
            reps[i + 1].type != RepetitionType.rest) {
          restBetween = reps[i].durationSeconds;
        }
      }
    }

    return NextRepStart(
      hand: hand,
      holdSeconds: work.lastOrNull?.durationSeconds,
      leftTarget: lastOf(RepetitionType.left)?.targetLoad,
      rightTarget: lastOf(RepetitionType.right)?.targetLoad,
      restBetweenSeconds: restBetween,
      setEndsWithRep: set.repetitions.isNotEmpty &&
          set.repetitions.last.type != RepetitionType.rest,
    );
  }
}

/// What a quick pick in select mode selects.
enum RepGroupKind { all, work, rest }

/// One quick pick: every rep, every work rep, or the rests of one length.
class RepGroup {
  const RepGroup({required this.kind, required this.ids, this.restSeconds});

  final RepGroupKind kind;
  final Set<String> ids;

  /// The rests' length, for a [RepGroupKind.rest] group.
  final int? restSeconds;

  /// The quick picks for [sets]: all, work reps, then rests by length
  /// (shortest first). Empty groups, and groups that would select the same
  /// reps as "all", are left out.
  static List<RepGroup> of(List<SetEntity> sets) {
    final all = sets.expand((s) => s.repetitions).toList();
    final work = all.where((r) => r.type != RepetitionType.rest);
    final restsByLength = <int, Set<String>>{};
    for (final r in all.where((r) => r.type == RepetitionType.rest)) {
      restsByLength.putIfAbsent(r.durationSeconds, () => {}).add(r.id);
    }
    final lengths = restsByLength.keys.toList()..sort();
    return [
      if (all.isNotEmpty)
        RepGroup(kind: RepGroupKind.all, ids: all.map((r) => r.id).toSet()),
      if (work.isNotEmpty && work.length < all.length)
        RepGroup(kind: RepGroupKind.work, ids: work.map((r) => r.id).toSet()),
      for (final seconds in lengths)
        if (restsByLength[seconds]!.length < all.length)
          RepGroup(
            kind: RepGroupKind.rest,
            ids: restsByLength[seconds]!,
            restSeconds: seconds,
          ),
    ];
  }
}

/// Changes to apply to the selected reps; null leaves that value as it is.
class RepetitionEdit {
  const RepetitionEdit({this.holdSeconds, this.targetLoad, this.restSeconds});

  /// The hold of every selected work rep.
  final int? holdSeconds;

  /// The target of every selected work rep.
  final double? targetLoad;

  /// The length of every selected rest.
  final int? restSeconds;

  bool get changesNothing =>
      holdSeconds == null && targetLoad == null && restSeconds == null;
}
