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

  static const _zstdMagic = [0x28, 0xB5, 0x2F, 0xFD];

  Future<MaxPullSessionMetrics> extract(String storedBlob) async {
    if (storedBlob.isEmpty) {
      throw const FormatException('This test has no force samples');
    }
    final compressed = _binary(base64Decode(storedBlob));
    final samples =
        await ZstdCompressionService.decompressTemporalBlob(compressed);
    if (samples == null || samples.isEmpty) {
      throw const FormatException('This test\'s force samples are empty');
    }
    return kIsWeb ? _decodeAndPick(samples) : compute(_decodeAndPick, samples);
  }

  /// Some rows were Base64-encoded twice; unwrap until Zstd data shows.
  Uint8List _binary(Uint8List bytes) {
    if (_hasZstdMagic(bytes)) return bytes;
    final text = String.fromCharCodes(bytes);
    if (RegExp(r'^[A-Za-z0-9+/]+={0,2}$').hasMatch(text)) {
      final inner = base64Decode(text);
      if (_hasZstdMagic(inner)) return inner;
    }
    throw const FormatException('Force samples are not Zstd data');
  }

  bool _hasZstdMagic(Uint8List bytes) {
    if (bytes.length < _zstdMagic.length) return false;
    for (var i = 0; i < _zstdMagic.length; i++) {
      if (bytes[i] != _zstdMagic[i]) return false;
    }
    return true;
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
