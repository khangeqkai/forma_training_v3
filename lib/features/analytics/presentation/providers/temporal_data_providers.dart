import 'dart:typed_data';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/temporal_force_data.dart';
import '../../domain/services/temporal_data_decoder.dart';

part 'temporal_data_providers.g.dart';

@riverpod
Future<List<TemporalForceData>> temporalData(
  Ref ref,
  Uint8List temporalDataBlob,
) async {
  try {
    return await TemporalDataDecoder.decode(temporalDataBlob);
  } catch (e) {
    throw Exception('Failed to decode temporal data: $e');
  }
}

@riverpod
Future<TemporalDataSummary> temporalDataSummary(
  Ref ref,
  Uint8List temporalDataBlob,
  DateTime sessionStart,
) async {
  try {
    final data = await TemporalDataDecoder.decode(temporalDataBlob);
    return TemporalDataDecoder.getSummary(data, temporalDataBlob, sessionStart);
  } catch (e) {
    throw Exception('Failed to get temporal data summary: $e');
  }
}