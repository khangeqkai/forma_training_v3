import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../../core/services/zstd_compression_service.dart';
import '../../../analytics/domain/entities/pull_entity.dart';
import '../../../analytics/domain/models/temporal_force_data.dart';
import '../../../analytics/domain/services/pull_detection_service.dart';
import '../../../analytics/domain/services/temporal_data_decoder.dart';
import '../entities/stats_inputs.dart';

/// Finds where each hand's strongest pull came in a max pull test, from its
/// stored force samples (Base64 text → Zstd → RLE+Delta → pulls).
///
/// Zstd runs on the main isolate (it goes through a plugin); decoding and
/// pull detection run in a background isolate on Android/iOS, inline in the
/// browser.
class PullOrderExtractor {
  const PullOrderExtractor();

  Future<PullOrder> extract(String storedBlob) async {
    if (storedBlob.isEmpty) {
      throw const FormatException('This test has no force samples');
    }
    final samples =
        await ZstdCompressionService.decodeStoredBlob(base64Decode(storedBlob));
    return kIsWeb
        ? _decodeAndOrder(samples)
        : compute(_decodeAndOrder, samples);
  }
}

Future<PullOrder> _decodeAndOrder(Uint8List samples) async {
  final data = await TemporalDataDecoder.decode(samples);
  final order = pullOrderOf(PullDetectionService.detectPulls(data));
  if (order.leftPulls == 0 && order.rightPulls == 0) {
    throw const FormatException('No pull found in this test');
  }
  return order;
}

/// Each hand's pulls in time order, and the position of its strongest (the
/// first one, when two are equal).
PullOrder pullOrderOf(List<PullEntity> pulls) {
  final ordered = [...pulls]
    ..sort((a, b) => a.startTimestampMs.compareTo(b.startTimestampMs));
  (int, int?) hand(HandSelection hand) {
    final own = ordered.where((pull) => pull.hand == hand).toList();
    if (own.isEmpty) return (0, null);
    var best = 0;
    for (var i = 1; i < own.length; i++) {
      if (own[i].maxForce > own[best].maxForce) best = i;
    }
    return (own.length, best + 1);
  }

  final (leftPulls, leftBest) = hand(HandSelection.left);
  final (rightPulls, rightBest) = hand(HandSelection.right);
  return PullOrder(
    leftPulls: leftPulls,
    rightPulls: rightPulls,
    leftBest: leftBest,
    rightBest: rightBest,
  );
}
