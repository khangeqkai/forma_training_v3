import 'package:intl/intl.dart';

import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../../train/domain/entities/repetition_entity.dart';
import '../../../train/domain/services/target_load_resolver.dart';
import '../entities/session_export_file.dart';
import '../entities/training_breakdown_analytics_entity.dart';
import '../entities/training_session_analytics_entity.dart';
import 'export_cancellation.dart';
import 'force_sample_blob_decoder.dart';
import 'rep_hand_resolver.dart';

/// Builds the CSV text of a session export.
///
/// Layout: a "Field,Value" block describing the session, a blank line, then
/// one titled table per section (training reps, force samples). Forces are in
/// kg and times in seconds whatever unit the app displays, so files from
/// different users compare directly.
///
/// Building yields to the event loop every few thousand rows, so a long
/// session does not freeze the UI (in a browser everything shares one thread).
class SessionCsvBuilder {
  const SessionCsvBuilder();

  static const String _timesNote =
      'Local time of the device that made this file, with its UTC offset';
  static const String _noiseFloorNote =
      'Readings below 5 kg are stored as 0 kg with no hand';
  static const String _textNote =
      'A leading \' marks text that a spreadsheet would otherwise run as a '
      'formula';

  Future<String> maxPull(
    MaxPullSessionEntity session,
    List<ForceSample>? samples, {
    ExportCancellation? cancellation,
  }) async {
    final csv = _CsvWriter(cancellation)
      ..row(['Forma Training session export'])
      ..row(['Field', 'Value'])
      ..row(['Session type', 'Max pull'])
      ..row(['Session ID', session.id])
      ..row(['Recorded at', _time(session.createdAt)])
      ..row(['Times', _timesNote])
      ..row(['Text', _textNote])
      ..row(['Device', session.deviceName])
      ..row(['Device size (mm)', _number(session.deviceSizeMm, 0)])
      ..row(['Body weight (kg)', _number(session.currentWeight, 1)])
      ..row([
        'Bouldering grade',
        _grade(session.boulderingScale, session.boulderingGrade)
      ])
      ..row([
        'Sport climbing grade',
        _grade(session.sportClimbingScale, session.sportClimbingGrade)
      ])
      ..row(['Session rating', session.sessionRating])
      ..row(['Notes', session.notes])
      ..row(['Max pull left (kg)', _number(session.maxPullLeft, 1)])
      ..row(['Max pull right (kg)', _number(session.maxPullRight, 1)])
      ..row(['Sample rate (Hz)', '${ForceSampleBlobDecoder.sampleRateHz}'])
      ..row(['Noise floor', _noiseFloorNote])
      ..row([
        'Force samples',
        samples == null ? 'Not recorded for this session' : '${samples.length}'
      ]);

    if (samples != null) {
      csv
        ..blank()
        ..row(['Force samples'])
        ..row(['time_s', 'hand', 'force_kg']);
      for (final sample in samples) {
        csv.row([
          _number(sample.timeSeconds, 3),
          sample.hand,
          _number(sample.forceKg, 1),
        ]);
        await csv.yieldPeriodically();
      }
    }
    return csv.toString();
  }

  /// [samplesByRep] holds the decoded readings of every rep that stored a
  /// recording, keyed by its breakdown `(set_index, rep_index)`.
  ///
  /// Throws a [FormatException] when a rep has no matching entry in the
  /// session's plan snapshot, rather than pairing it with the wrong target.
  ///
  /// [maxes] are the maxes the plan's percent targets are a percent of (null
  /// in manual mode). When they could not be determined, pass the reason in
  /// [maxesUnavailableReason]: every percent target then says so in the file
  /// instead of showing a blank or a guessed value.
  Future<String> training(
    TrainingSessionAnalyticsEntity session,
    List<TrainingBreakdownAnalyticsEntity> reps,
    Map<(int, int), List<ForceSample>> samplesByRep, {
    HandMaxes? maxes,
    String? maxesUnavailableReason,
    ExportCancellation? cancellation,
  }) async {
    final profile = session.trainingProfileSnapshot;
    final device = session.deviceSnapshot;
    final metrics = session.climbingMetricsSnapshot;
    final sortedReps = [...reps]..sort((a, b) {
        final bySet = a.setIndex.compareTo(b.setIndex);
        return bySet != 0 ? bySet : a.repIndex.compareTo(b.repIndex);
      });

    final csv = _CsvWriter(cancellation)
      ..row(['Forma Training session export'])
      ..row(['Field', 'Value'])
      ..row(['Session type', 'Training'])
      ..row(['Session ID', session.id])
      ..row(['Training plan', profile.name])
      ..row(['Target mode', _targetModeLabel(profile.targetPowerMode)])
      ..row(['Started at', _time(session.startedAt)])
      ..row(['Completed at', _time(session.completedAt)])
      ..row(['Times', _timesNote])
      ..row(['Text', _textNote])
      ..row(['Duration (s)', _number(session.actualDurationSeconds, 1)])
      ..row([
        'Work reps completed',
        '${session.completedRepsCount} of ${session.totalRepsCount}'
      ])
      ..row(['All reps completed', session.allRepsCompleted ? 'yes' : 'no'])
      ..row(['Device', device?.name])
      ..row(['Device size (mm)', _number(device?.sizeMm, 0)])
      ..row(['Device max pull left (kg)', _number(device?.maxLeftKg, 1)])
      ..row(['Device max pull right (kg)', _number(device?.maxRightKg, 1)])
      ..row(['Body weight (kg)', _number(metrics?.weightKg, 1)])
      ..row([
        'Bouldering grade',
        _grade(metrics?.boulderingScale, metrics?.boulderingGrade)
      ])
      ..row([
        'Sport climbing grade',
        _grade(metrics?.sportClimbingScale, metrics?.sportClimbingGrade)
      ])
      ..row(['Session rating', session.sessionRating])
      ..row(['Notes', session.notes])
      ..row(['Sample rate (Hz)', '${ForceSampleBlobDecoder.sampleRateHz}'])
      ..row(['Noise floor', _noiseFloorNote])
      ..row([
        'Sample time',
        'Seconds since the rep\'s recording started, which is when the pull '
            'first passed 2 kg'
      ])
      ..blank()
      ..row(['Reps'])
      ..row([
        'set',
        'set_name',
        'rep',
        'rep_type',
        'hand',
        'planned_duration_s',
        'actual_duration_s',
        'target_load',
        'target_unit',
        'target_kg',
        'max_force_kg',
        'avg_force_kg',
        'time_above_target_s',
        'outcome',
        'started_at',
      ]);

    for (final rep in sortedReps) {
      // Checks the rep against the plan, so the set index is valid below.
      final planned = const RepHandResolver().plannedRep(profile, rep);
      final set = profile.sets[rep.setIndex - 1];
      csv.row([
        '${rep.setIndex}',
        set.name,
        '${rep.repIndex}',
        rep.repType,
        planned.type == 'rest' ? null : planned.type,
        '${planned.durationSeconds}',
        _number(rep.actualDurationSeconds, 2),
        _number(planned.targetLoad, 1),
        planned.targetLoad == null
            ? null
            : _targetUnit(profile.targetPowerMode),
        _targetKgCell(profile.targetPowerMode, planned, maxes,
            maxesUnavailableReason),
        _number(rep.actualMaxForce, 1),
        _number(rep.actualAvgForce, 1),
        _number(rep.timeAboveTargetSeconds, 2),
        rep.repOutcome,
        _time(rep.startedAt),
      ]);
    }

    csv
      ..blank()
      ..row(['Force samples'])
      ..row(['set', 'rep', 'hand', 'time_s', 'force_kg']);
    for (final rep in sortedReps) {
      final samples = samplesByRep[(rep.setIndex, rep.repIndex)];
      if (samples == null) continue;
      final setCell = '${rep.setIndex}';
      final repCell = '${rep.repIndex}';
      for (final sample in samples) {
        csv.row([
          setCell,
          repCell,
          sample.hand,
          _number(sample.timeSeconds, 3),
          _number(sample.forceKg, 1),
        ]);
        await csv.yieldPeriodically();
      }
    }
    return csv.toString();
  }

  /// The target_kg cell: the target in kg, empty for a rest or a rep with no
  /// load, or "unavailable (reason)" when a percent target has no max to
  /// take its percent of. Never a blank or a guess for a target that exists.
  String? _targetKgCell(
    String mode,
    RepSnapshot planned,
    HandMaxes? maxes,
    String? maxesUnavailableReason,
  ) {
    final load = planned.targetLoad;
    if (load == null || planned.type == 'rest') return null;
    final powerMode = TargetPowerMode.fromJson(mode);
    if (powerMode != TargetPowerMode.manual) {
      if (maxesUnavailableReason != null) {
        return 'unavailable ($maxesUnavailableReason)';
      }
      if (maxes == null) {
        throw FormatException(
            'The maxes for the "$mode" targets were not supplied');
      }
    }
    try {
      return _number(
        TargetLoadResolver.toKg(
          mode: powerMode,
          targetLoad: load,
          hand: RepetitionType.fromJson(planned.type),
          maxes: maxes,
        ),
        1,
      );
    } on TargetMaxMissing catch (e) {
      return 'unavailable (${e.message})';
    }
  }

  String _targetModeLabel(String mode) => switch (mode) {
        'manual' => 'Manual (kg)',
        'percentMaxPull' => '% of max pull',
        'percentTodaysMaxPull' => '% of today\'s max pull',
        _ => throw FormatException('Unknown target mode "$mode"'),
      };

  String _targetUnit(String mode) => mode == 'manual' ? 'kg' : '%';

  static String? _grade(String? scale, String? grade) {
    if (grade == null || grade.isEmpty) return null;
    return (scale == null || scale.isEmpty) ? grade : '$grade ($scale)';
  }

  static String? _number(double? value, int decimals) =>
      value?.toStringAsFixed(decimals);

  // Fixed locale: ISO 8601 needs ASCII digits whatever the app's locale.
  static final DateFormat _localFormat =
      DateFormat("yyyy-MM-dd'T'HH:mm:ss", 'en_US');

  /// ISO 8601 local time with the UTC offset, e.g. 2026-12-08T14:30:00+01:00.
  ///
  /// Saved times carry no offset (they are written as local wall-clock time),
  /// so they cannot honestly be labelled UTC; the offset written is the
  /// exporting device's.
  static String _time(DateTime time) {
    final local = time.toLocal();
    final offset = local.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final minutes = offset.inMinutes.abs();
    final hh = (minutes ~/ 60).toString().padLeft(2, '0');
    final mm = (minutes % 60).toString().padLeft(2, '0');
    return '${_localFormat.format(local)}$sign$hh:$mm';
  }
}

/// RFC 4180 CSV with CRLF line ends and a UTF-8 byte order mark, so Excel
/// opens accented text and emoji in notes correctly.
class _CsvWriter {
  _CsvWriter(this._cancellation);

  final ExportCancellation? _cancellation;
  final StringBuffer _buffer = StringBuffer('\uFEFF');
  int _rowsSinceYield = 0;

  static const int _rowsPerYield = 4000;

  void row(List<String?> cells) {
    for (var i = 0; i < cells.length; i++) {
      if (i > 0) _buffer.write(',');
      final cell = cells[i];
      if (cell != null) _buffer.write(_escape(cell));
    }
    _buffer.write('\r\n');
  }

  void blank() => _buffer.write('\r\n');

  Future<void> yieldPeriodically() async {
    if (++_rowsSinceYield < _rowsPerYield) return;
    _rowsSinceYield = 0;
    await Future<void>.delayed(Duration.zero);
    _cancellation?.check();
  }

  static const int _quote = 0x22; // "
  static const int _comma = 0x2C; // ,
  static const int _cr = 0x0D;
  static const int _lf = 0x0A;

  /// Spreadsheets run a cell that starts with one of these as a formula.
  static const Set<String> _formulaStarts = {'=', '+', '-', '@', '\t', '\r'};

  static String _escape(String cell) {
    var text = cell;
    // Text a user typed (notes, plan and set names) must stay text when the
    // file is opened in Excel or Sheets. Negative numbers are left alone.
    if (text.isNotEmpty &&
        _formulaStarts.contains(text[0]) &&
        double.tryParse(text) == null) {
      text = "'$text";
    }
    for (final unit in text.codeUnits) {
      if (unit == _quote || unit == _comma || unit == _cr || unit == _lf) {
        return '"${text.replaceAll('"', '""')}"';
      }
    }
    return text;
  }

  @override
  String toString() => _buffer.toString();
}
