import 'package:freezed_annotation/freezed_annotation.dart';

part 'best_max_pull_stats_entity.freezed.dart';

@freezed
class BestMaxPullStatsEntity with _$BestMaxPullStatsEntity {
  const factory BestMaxPullStatsEntity({
    required double bestLeftHand,
    required double bestRightHand,
    required DateTime lastUpdated,
    DateTime? dateFilter,
    DateTime? bestLeftHandDate,
    DateTime? bestRightHandDate,
    String? bestLeftHandDeviceName,
    String? bestRightHandDeviceName,
    String? selectedDeviceId,
    String? selectedDeviceName,
  }) = _BestMaxPullStatsEntity;

  const BestMaxPullStatsEntity._();

  /// Get the overall best max pull value between both hands
  double get overallBest {
    return bestLeftHand > bestRightHand ? bestLeftHand : bestRightHand;
  }

  /// Check if both hands have recorded data
  bool get hasBothHandsData {
    return bestLeftHand > 0 && bestRightHand > 0;
  }

  /// Get the dominant hand based on best values
  String get dominantHand {
    if (bestLeftHand == bestRightHand) return 'balanced';
    return bestLeftHand > bestRightHand ? 'left' : 'right';
  }

  /// Check if any data exists
  bool get hasAnyData {
    return bestLeftHand > 0 || bestRightHand > 0;
  }
}