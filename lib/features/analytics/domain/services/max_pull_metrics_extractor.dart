import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../../core/services/zstd_compression_service.dart';
import '../entities/max_pull_trend_entity.dart';
import 'max_pull_trend_metric_picker.dart';
import 'pull_detection_service.dart';
import 'temporal_data_decoder.dart';

/// Works out a max pull test's strength numbers from its stored force
/// samples: Base64 text → Zstd → RLE+Delta samples → pulls → each hand's
/// strongest pull.
///
/// Zstd runs on the main isolate (it goes through a plugin); decoding and
/// pull detection run in a background isolate on Android/iOS, inline in the
/// browser.
class MaxPullMetricsExtractor {
  const MaxPullMetricsExtractor();

  Future<MaxPullSessionMetrics> extract(String storedBlob) async {
    if (storedBlob.isEmpty) {
      throw const FormatException('This test has no force samples');
    }
    final samples =
        await ZstdCompressionService.decodeStoredBlob(base64Decode(storedBlob));
    return kIsWeb ? _decodeAndPick(samples) : compute(_decodeAndPick, samples);
  }

}

Future<MaxPullSessionMetrics> _decodeAndPick(Uint8List samples) async {
  final data = await TemporalDataDecoder.decode(samples);
  final pulls = PullDetectionService.detectPulls(data);
  final metrics = const MaxPullTrendMetricPicker().pick(pulls);
  if (!metrics.hasAnyPull) {
    throw const FormatException('No pull found in this test');
  }
  return metrics;
}
