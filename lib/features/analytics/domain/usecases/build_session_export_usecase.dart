import 'dart:convert';
import 'dart:typed_data';

import 'package:intl/intl.dart';

import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../../train/domain/services/target_load_resolver.dart';
import '../entities/session_export_file.dart';
import '../entities/training_breakdown_analytics_entity.dart';
import '../entities/training_session_analytics_entity.dart';
import '../services/export_cancellation.dart';
import '../services/force_sample_blob_decoder.dart';
import '../services/session_csv_builder.dart';

/// Turns a saved session, with every raw force reading it recorded, into a
/// CSV file. Throws if any stored recording cannot be decoded: an export
/// with readings silently missing would look complete when it is not.
class BuildSessionExportUseCase {
  const BuildSessionExportUseCase({
    ForceSampleBlobDecoder decoder = const ForceSampleBlobDecoder(),
    SessionCsvBuilder csvBuilder = const SessionCsvBuilder(),
  })  : _decoder = decoder,
        _csvBuilder = csvBuilder;

  final ForceSampleBlobDecoder _decoder;
  final SessionCsvBuilder _csvBuilder;

  static const String _mimeType = 'text/csv';

  /// [cancellation] stops a build that is no longer wanted: it then throws
  /// [ExportCancelledException].
  Future<SessionExportFile> maxPull(
    MaxPullSessionEntity session, {
    ExportCancellation? cancellation,
  }) async {
    if (session.temporalDataUnreadable) {
      throw const FormatException(
          'The force recording of this max pull is stored in a damaged form');
    }
    final blob = session.temporalDataBlob;
    final samples =
        blob == null ? null : await _decode(blob, 'max pull', cancellation);

    return _file(
      'forma_max-pull_${_stamp(session.createdAt)}.csv',
      await _csvBuilder.maxPull(session, samples, cancellation: cancellation),
    );
  }

  /// [maxes] and [maxesUnavailableReason] are as in
  /// [SessionCsvBuilder.training].
  Future<SessionExportFile> training(
    TrainingSessionAnalyticsEntity session,
    List<TrainingBreakdownAnalyticsEntity> reps, {
    HandMaxes? maxes,
    String? maxesUnavailableReason,
    ExportCancellation? cancellation,
  }) async {
    final samplesByRep = <(int, int), List<ForceSample>>{};
    for (final rep in reps) {
      final label = 'set ${rep.setIndex} rep ${rep.repIndex}';
      if (rep.temporalBlobUnreadable) {
        throw FormatException(
            'Force data for $label is stored in a damaged form');
      }
      final blob = rep.temporalBlobData;
      if (blob == null) continue;
      samplesByRep[(rep.setIndex, rep.repIndex)] =
          await _decode(blob, label, cancellation);
      cancellation?.check();
    }

    final planSlug = _slug(session.trainingProfileSnapshot.name);
    final namePart = planSlug.isEmpty ? '' : '${planSlug}_';
    return _file(
      'forma_training_$namePart${_stamp(session.startedAt)}.csv',
      await _csvBuilder.training(session, reps, samplesByRep,
          maxes: maxes,
          maxesUnavailableReason: maxesUnavailableReason,
          cancellation: cancellation),
    );
  }

  Future<List<ForceSample>> _decode(
    Uint8List blob,
    String label,
    ExportCancellation? cancellation,
  ) async {
    try {
      return await _decoder.decode(blob, cancellation: cancellation);
    } on FormatException catch (e) {
      throw FormatException('Force data for $label: ${e.message}');
    }
  }

  SessionExportFile _file(String fileName, String csv) => SessionExportFile(
        fileName: fileName,
        mimeType: _mimeType,
        bytes: utf8.encode(csv),
      );

  /// Local time, as the user saw the session in the app.
  /// Fixed locale: a file name needs ASCII digits whatever the app's locale.
  static String _stamp(DateTime time) =>
      DateFormat('yyyy-MM-dd_HH-mm', 'en_US').format(time.toLocal());

  /// Longest plan-name part of a file name, keeping the whole name far below
  /// the 255-byte limit of file systems and browsers.
  static const int _maxSlugLength = 40;

  /// The plan name reduced to `a-z0-9-` for a safe file name and cut to
  /// [_maxSlugLength]; empty when nothing of it survives (e.g. a name in a
  /// non-Latin script).
  static String _slug(String name) {
    final slug = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    final cut =
        slug.length > _maxSlugLength ? slug.substring(0, _maxSlugLength) : slug;
    return cut.replaceAll(RegExp(r'^-+|-+$'), '');
  }
}
