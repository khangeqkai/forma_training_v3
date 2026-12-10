import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/services/hold_zone_tracker.dart';

part 'hold_zone_provider.g.dart';

/// The [HoldZone] the structured training screen shows: its background and
/// target band colour. Set by the session's rep flow on every force reading.
@riverpod
class HoldZoneNotifier extends _$HoldZoneNotifier {
  @override
  HoldZone build() => HoldZone.none;

  void show(HoldZone zone) {
    if (state != zone) state = zone;
  }
}
