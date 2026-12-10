import '../entities/repetition_entity.dart';
import '../entities/training_session_state_entity.dart';
import 'structured_training_target_service.dart';

/// Where the live force sits against the rep's target zone during a hold.
///
/// The structured training screen colours its background by it: [inZone]
/// green, [under] red, [over] amber, [none] the normal background.
enum HoldZone { none, inZone, under, over }

/// Works out the [HoldZone] to show, holding a change back until it has
/// lasted [settle] so force wobbling at a zone edge doesn't flash the screen.
class HoldZoneTracker {
  HoldZoneTracker({this.settle = const Duration(milliseconds: 500)});

  final Duration settle;

  HoldZone _shown = HoldZone.none;
  HoldZone? _pending;
  DateTime? _pendingSince;

  /// The zone measured for [session] at force [kg] against [zone].
  ///
  /// [HoldZone.none] outside a hold, except that a failed rep stays
  /// [HoldZone.under] until the user lets go.
  static HoldZone measure(
    TrainingSessionStateEntity session,
    double kg,
    StructuredTrainingTargetZone? zone,
  ) {
    if (session.isShowingDown) {
      return session.isFailedDown ? HoldZone.under : HoldZone.none;
    }
    final rep = session.currentRepetition;
    if (!session.isInHoldPhase ||
        session.isInRestPhase ||
        rep == null ||
        rep.type == RepetitionType.rest ||
        zone == null) {
      return HoldZone.none;
    }
    if (kg < zone.lowerBound) return HoldZone.under;
    if (kg > zone.upperBound) return HoldZone.over;
    return HoldZone.inZone;
  }

  /// Feeds the zone [measured] at [now] and returns the zone to show.
  ///
  /// Starting and ending a hold show at once; a change between zones shows
  /// once it has lasted [settle].
  HoldZone update(HoldZone measured, DateTime now) {
    if (measured == _shown) {
      _pending = null;
      return _shown;
    }
    if (measured == HoldZone.none || _shown == HoldZone.none) {
      _shown = measured;
      _pending = null;
      return _shown;
    }
    if (_pending != measured) {
      _pending = measured;
      _pendingSince = now;
      return _shown;
    }
    if (now.difference(_pendingSince!) >= settle) {
      _shown = measured;
      _pending = null;
    }
    return _shown;
  }
}
