import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Stops new hand-typed layout numbers from creeping into the UI.
///
/// Two kinds of literal are counted in every hand-written file under `lib/`:
/// - off-grid: a spacing, size or radius number that is not a multiple of 4
///   (`EdgeInsets`, `SizedBox`, `width:`, `circular(` ...);
/// - raw font size: `fontSize: <number>` instead of a theme text style.
///
/// Existing code is grandfathered in `design_token_baseline.json`. A file may
/// never go above its baseline; when you remove literals, lower the baseline
/// by regenerating it (the test tells you when):
///
///   cmd.exe /c "set UPDATE_DESIGN_TOKEN_BASELINE=1&& flutter test test/design_system"
///
/// Use the tokens instead: `AppSpacing`, `AppEdgeInsets`, `AppBorderRadius`,
/// `AppComponentHeights`, `BottomBarGeometry`, and
/// for text, `GridTypography` size and line-height pairs.
void main() {
  const baselinePath = 'test/design_system/design_token_baseline.json';

  test('no new off-grid or raw font-size literals in lib/', () {
    final found = _scanLib();
    final baselineFile = File(baselinePath);

    if (Platform.environment['UPDATE_DESIGN_TOKEN_BASELINE'] == '1') {
      final json = {
        for (final entry in found.entries)
          if (!entry.value.isEmpty) entry.key: entry.value.toJson(),
      };
      baselineFile.writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(json)}\n',
      );
      return;
    }

    final raw =
        jsonDecode(baselineFile.readAsStringSync()) as Map<String, dynamic>;
    final baseline = raw.map((file, value) =>
        MapEntry(file, _Allowed.fromJson(value as Map<String, dynamic>)));

    final grown = <String>[];
    final shrunk = <String>[];
    for (final file in {...found.keys, ...baseline.keys}) {
      final now = found[file] ?? _Found();
      final allowed = baseline[file] ?? const _Allowed(0, 0);
      final moreOffGrid = now.offGrid.length > allowed.offGrid;
      final moreFontSize = now.rawFontSize.length > allowed.rawFontSize;
      if (moreOffGrid || moreFontSize) {
        grown.add([
          '$file: off-grid ${now.offGrid.length} (allowed '
              '${allowed.offGrid}), raw fontSize '
              '${now.rawFontSize.length} (allowed ${allowed.rawFontSize})',
          if (moreOffGrid) ...now.offGrid.map((line) => '    off-grid  $line'),
          if (moreFontSize)
            ...now.rawFontSize.map((line) => '    fontSize  $line'),
        ].join('\n'));
      } else if (now.offGrid.length < allowed.offGrid ||
          now.rawFontSize.length < allowed.rawFontSize) {
        shrunk.add(file);
      }
    }

    expect(
      grown,
      isEmpty,
      reason: 'New hand-typed layout numbers. Use design tokens instead '
          '(see this test file for the list):\n${grown.join('\n')}',
    );
    expect(
      shrunk,
      isEmpty,
      reason: 'These files now have fewer literals than the baseline. Lock '
          'the improvement in by regenerating the baseline (see the comment '
          'at the top of this test):\n${shrunk.join('\n')}',
    );
  });
}

final _layoutArgument = RegExp(
  r'(EdgeInsets\.\w+\(|SizedBox\(|\bheight:|\bwidth:|circular\(|\btop:|'
  r'\bbottom:|\bleft:|\bright:|horizontal:|vertical:|\bspacing:|runSpacing:)',
);

/// Lines whose numbers are not layout: colours, timing, opacity, scale...
final _notLayout = RegExp(
  r'opacity|alpha|Duration|milliseconds|seconds|flex|fontSize|letterSpacing|'
  r'strokeWidth|elevation|blurRadius|spreadRadius|withValues|\.\d+\s*\*|'
  r'\*\s*0\.|maxLines|fontWeight|scale|Offset\(|Color\(|0x',
);

final _number = RegExp(r'(?<![\w.])(\d+(?:\.\d+)?)(?![\w.])');
final _rawFontSize = RegExp(r'fontSize:\s*\d');

Map<String, _Found> _scanLib() {
  final found = <String, _Found>{};
  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => _isHandWrittenUi(file.path.replaceAll(r'\', '/')));

  for (final file in files) {
    final path = file.path.replaceAll(r'\', '/');
    final fileFound = _Found();
    final lines = file.readAsLinesSync();
    final code = [for (final line in lines) line.split('//').first];

    // Whole-file match: a font size may sit on the line after `fontSize:`.
    final joined = code.join('\n');
    for (final match in _rawFontSize.allMatches(joined)) {
      final i = '\n'.allMatches(joined.substring(0, match.start)).length;
      fileFound.rawFontSize.add('${i + 1}: ${lines[i].trim()}');
    }

    for (var i = 0; i < lines.length; i++) {
      final location = '${i + 1}: ${lines[i].trim()}';
      if (!_layoutArgument.hasMatch(code[i]) || _notLayout.hasMatch(code[i])) {
        continue;
      }
      final offGrid = _number.allMatches(code[i]).any((match) {
        final value = double.parse(match.group(1)!);
        return value > 2 && value % 4 != 0;
      });
      if (offGrid) fileFound.offGrid.add(location);
    }
    found[path] = fileFound;
  }
  return found;
}

/// Hand-written Dart outside the token definitions in `lib/core/theme/`.
bool _isHandWrittenUi(String path) =>
    path.endsWith('.dart') &&
    !path.endsWith('.g.dart') &&
    !path.endsWith('.freezed.dart') &&
    !path.startsWith('lib/core/theme/');

/// Literals found in one file, with their lines for the failure message.
class _Found {
  final offGrid = <String>[];
  final rawFontSize = <String>[];

  bool get isEmpty => offGrid.isEmpty && rawFontSize.isEmpty;

  Map<String, int> toJson() => {
        if (offGrid.isNotEmpty) 'offGrid': offGrid.length,
        if (rawFontSize.isNotEmpty) 'rawFontSize': rawFontSize.length,
      };
}

/// How many literals of each kind a file may still hold.
class _Allowed {
  const _Allowed(this.offGrid, this.rawFontSize);

  _Allowed.fromJson(Map<String, dynamic> json)
      : offGrid = json['offGrid'] as int? ?? 0,
        rawFontSize = json['rawFontSize'] as int? ?? 0;

  final int offGrid;
  final int rawFontSize;
}
