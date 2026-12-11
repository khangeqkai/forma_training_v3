import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Keeps the UI on the design system.
///
/// Every hand-written file under `lib/` (outside the token definitions in
/// `lib/core/theme/`) is scanned for the rules below. Existing code is
/// grandfathered per file in `design_token_baseline.json`; a file may never go
/// above its baseline. When you remove violations, lower the baseline by
/// regenerating it (the test tells you when):
///
///   cmd.exe /c "set UPDATE_DESIGN_TOKEN_BASELINE=1&& flutter test test/design_system"
///
/// Rules, and what to use instead:
/// - layoutNumber: a number above 2 in a spacing, size, position or radius
///   argument. Use `AppSpacing`, `AppEdgeInsets`, `AppComponentHeights`,
///   `AppComponentSizes`, `AppIconSizes`, `BottomBarGeometry`, or a named
///   constant for a one-off measurement.
/// - radius: `circular(<number>)`. Use `AppBorderRadius` / `AppBorderRadii`.
/// - fontSize: any `fontSize:`. Use a `textTheme` role; screen scaling is
///   applied to the whole theme (`ResponsiveTextTheme`).
/// - alpha: a typed opacity (`withValues(alpha: 0.3)`, `withOpacity`,
///   `withAlpha`, `opacity: 0.5`). Use `AppOpacity`.
/// - color: `Color(0x..)`, `Color.fromRGBO/ARGB` or `Colors.*` other than
///   `Colors.transparent`. Use `colorScheme` roles or `AppColors`. Data and
///   domain layers are exempt (stored device colours).
/// - surface: a hand-built `BackdropFilter`, `Dialog` or `AlertDialog`
///   outside `lib/core/widgets/`. Use `GlassCard`, `GlassPanel`,
///   `GlassDialog` or `GlassmorphicDialogWidget`.
/// - showDialog: Flutter's `showDialog` outside `lib/core/widgets/` (a quick
///   plain fade). Use `showGlassDialog`, which gives every dialog the app's
///   pop-up motion.
/// - elevatedButton: use `FilledButton` (themed in `AppTheme`).
/// - gestureDetector: a bare `GestureDetector` (no hand pointer with a
///   mouse). Use `TapTarget`, or a button or `InkWell`.
/// - textLiteral: `Text('Words')`. Put copy in a strings class.
/// - retiredTextRole: `labelSmall` (10px, too small to read). Use
///   `labelMedium`.
/// - fontWeight: any `FontWeight.*`. Each text role carries its weight; to
///   stress words in body or label text use `AppFontWeight.emphasis`.
/// - textAlpha: a text colour faded with an alpha (`color:
///   primary.withValues(alpha: ...)` in a text style). Use
///   `AppColors.textSecondary` or `AppColors.textTertiary`; coloured text
///   (red, gold) is used at full strength.
/// - effect: a typed `blurRadius`, `spreadRadius` or `letterSpacing`. Use
///   `AppShadow`, `AppBlur` or `AppLetterSpacing`.
/// - motion: an animation `duration: Duration(milliseconds: ...)`. Use
///   `AppDurations` (fast, medium, slow, cueFade).
/// - spacingAsSize: a spacing token used as a radius or multiplied into a
///   size (`circular(AppSpacing.xs)`, `AppSpacing.xxxl * 2`), or padding
///   pieced together (`AppEdgeInsets.xs.add(...)`). Use `AppBorderRadius`,
///   `AppComponentSizes` / a named size constant, or one `AppEdgeInsets` step.
/// - loadingSpinner: a `CircularProgressIndicator` in an async `loading:`
///   branch. Show the content's shape with `InsightPlaceholder` (and fade the
///   content in with `ContentSwap`); spinners are for actions under way.
/// - fileLength: more than 600 lines.
void main() {
  const baselinePath = 'test/design_system/design_token_baseline.json';

  test('UI code stays on the design system', () {
    final found = _scanLib();
    final baselineFile = File(baselinePath);

    if (Platform.environment['UPDATE_DESIGN_TOKEN_BASELINE'] == '1') {
      final json = {
        for (final entry in found.entries)
          if (entry.value.hasViolations)
            entry.key: {
              for (final rule in entry.value.entries)
                if (rule.value.isNotEmpty) rule.key: rule.value.length,
            },
      };
      baselineFile.writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(json)}\n',
      );
      return;
    }

    final raw =
        jsonDecode(baselineFile.readAsStringSync()) as Map<String, dynamic>;

    final grown = <String>[];
    final shrunk = <String>[];
    for (final file in {...found.keys, ...raw.keys}) {
      final now = found[file] ?? const <String, List<String>>{};
      final allowed = (raw[file] as Map<String, dynamic>?) ?? const {};
      for (final rule in _rules) {
        final count = now[rule]?.length ?? 0;
        final limit = allowed[rule] as int? ?? 0;
        if (count > limit) {
          grown.add([
            '$file: $rule $count (allowed $limit)',
            ...now[rule]!.map((line) => '    $line'),
          ].join('\n'));
        } else if (count < limit) {
          shrunk.add('$file: $rule $count (baseline $limit)');
        }
      }
    }

    expect(
      grown,
      isEmpty,
      reason: 'UI code off the design system (see the rules at the top of '
          'this test):\n${grown.join('\n')}',
    );
    expect(
      shrunk,
      isEmpty,
      reason: 'These files now have fewer violations than the baseline. Lock '
          'the improvement in by regenerating the baseline (see the comment '
          'at the top of this test):\n${shrunk.join('\n')}',
    );
  });
}

const _rules = [
  'layoutNumber',
  'radius',
  'fontSize',
  'alpha',
  'color',
  'surface',
  'showDialog',
  'elevatedButton',
  'gestureDetector',
  'textLiteral',
  'retiredTextRole',
  'fontWeight',
  'textAlpha',
  'effect',
  'motion',
  'spacingAsSize',
  'loadingSpinner',
  'fileLength',
];

const _maxFileLines = 600;

final _layoutArgument = RegExp(
  r'(EdgeInsets\.\w+\(|SizedBox\(|\bheight:|\bwidth:|\btop:|\bbottom:|'
  r'\bleft:|\bright:|horizontal:|vertical:|\bspacing:|runSpacing:|\bsize:|'
  r'Size\(|Size\.\w+\(|\bradius:|\bmaxWidth:|\bminWidth:|\bmaxHeight:|'
  r'\bminHeight:|\bstart:|\bend:)',
);

/// Lines whose numbers are not layout: colours, timing, opacity, maths...
final _notLayout = RegExp(
  r'opacity|alpha|Duration|milliseconds|seconds|flex|fontSize|letterSpacing|'
  r'strokeWidth|elevation|blurRadius|spreadRadius|withValues|\.\d+\s*\*|'
  r'\*\s*0\.|maxLines|fontWeight|scale|Offset\(|Color\(|0x|clamp\(|'
  r'\bmin\(|\bmax\(|sigma|\[\d|\bstops:',
);

final _number = RegExp(r'(?<![\w.])(\d+(?:\.\d+)?)(?![\w.])');
final _radius = RegExp(r'circular\(\s*\d');
final _fontSize = RegExp(r'\bfontSize:');
final _alpha = RegExp(
  r'withValues\(\s*alpha:\s*(?!0(?:\.0)?\s*\)|1(?:\.0)?\s*\))\d|'
  r'\.withOpacity\(|\.withAlpha\(|\bopacity:\s*0?\.\d',
);
final _color = RegExp(
  r'\bColor\(\s*0x|\bColor\.from(RGBO|ARGB)\(|\bColors\.(?!transparent\b)\w',
);
final _surface = RegExp(r'\bBackdropFilter\(|\bAlertDialog\(|(?<![\w.])Dialog\(');
final _showDialog = RegExp(r'(?<![\w.])showDialog\s*(<[^>(]*>)?\s*\(');
final _elevated = RegExp(r'\bElevatedButton\b');
final _gestureDetector = RegExp(r'\bGestureDetector\(');
final _textLiteral = RegExp(r'''\bText\(\s*(?:const\s+)?['"][A-Za-z]''');
final _retiredTextRole = RegExp(r'\blabelSmall\b');
final _fontWeight = RegExp(r'\bFontWeight\.');
final _effect = RegExp(
  r'\bblurRadius:\s*-?\d|\bspreadRadius:\s*-?[1-9]|\bletterSpacing:\s*-?\d',
);
final _motion =
    RegExp(r'\bduration:\s*(?:const\s+)?Duration\(\s*milliseconds:');
final _loadingSpinner = RegExp(
  r'loading:\s*\(\)\s*(?:=>|\{)[^;]{0,200}?CircularProgressIndicator',
);
final _spacingAsSize = RegExp(
  r'circular\(\s*AppSpacing\.|\bradius:\s*AppSpacing\.|'
  r'AppSpacing\.\w+\s*\*|\*\s*AppSpacing\.|AppEdgeInsets\.\w+\s*\.add\(',
);

/// A white or theme colour faded with an alpha, used as a text colour.
final _fadedColour = RegExp(r'\.withValues\(\s*alpha:');

/// Positions of text colours faded with an alpha: a `color:` argument of a
/// text style call (`copyWith` on a text style, `TextStyle(`, `_base(`)
/// whose value contains `.withValues(alpha:`.
Iterable<int> _textAlphaMatches(String code) sync* {
  for (final match in _fadedColour.allMatches(code)) {
    // Walk back to the call that holds this argument.
    var depth = 0;
    var open = -1;
    for (var i = match.start - 1; i >= 0; i--) {
      final c = code[i];
      if (c == ')' || c == ']' || c == '}') {
        depth++;
      } else if (c == '(' || c == '[' || c == '{') {
        if (depth == 0) {
          open = i;
          break;
        }
        depth--;
      }
    }
    if (open < 0) continue;
    final head = code.substring(open < 200 ? 0 : open - 200, open).trimRight();
    final textCall = head.endsWith('TextStyle') ||
        head.endsWith('_base') ||
        RegExp(r'(textTheme\s*\.\s*\w+|InsightText\.\w+\(\w+\)|[sS]tyle|label)'
                r'\s*[?!]?\s*\.\s*copyWith$')
            .hasMatch(head);
    if (!textCall) continue;
    final args = code.substring(open, match.start);
    final names = RegExp(r'(\w+)\s*:(?!:)').allMatches(args).toList();
    if (names.isNotEmpty && names.last.group(1) == 'color') yield match.start;
  }
}

Map<String, Map<String, List<String>>> _scanLib() {
  final found = <String, Map<String, List<String>>>{};
  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => _isHandWrittenUi(file.path.replaceAll(r'\', '/')));

  for (final file in files) {
    final path = file.path.replaceAll(r'\', '/');
    final rules = {for (final rule in _rules) rule: <String>[]};
    final lines = file.readAsLinesSync();
    final code = [for (final line in lines) _stripComment(line)];
    final colorRule = !path.contains('/data/') && !path.contains('/domain/');
    final surfaceRule = !path.startsWith('lib/core/widgets/');

    // Whole-file matches: an argument may sit on the line after its name.
    final joined = code.join('\n');
    void wholeFile(String rule, RegExp pattern) {
      for (final match in pattern.allMatches(joined)) {
        final i = '\n'.allMatches(joined.substring(0, match.start)).length;
        rules[rule]!.add('${i + 1}: ${lines[i].trim()}');
      }
    }

    wholeFile('fontSize', _fontSize);
    wholeFile('motion', _motion);
    for (final start in _textAlphaMatches(joined)) {
      final i = '\n'.allMatches(joined.substring(0, start)).length;
      rules['textAlpha']!.add('${i + 1}: ${lines[i].trim()}');
    }
    wholeFile('alpha', _alpha);
    wholeFile('textLiteral', _textLiteral);
    wholeFile('loadingSpinner', _loadingSpinner);

    for (var i = 0; i < lines.length; i++) {
      final line = code[i];
      final location = '${i + 1}: ${lines[i].trim()}';
      if (_radius.hasMatch(line)) rules['radius']!.add(location);
      if (colorRule && _color.hasMatch(line)) rules['color']!.add(location);
      if (surfaceRule && _surface.hasMatch(line)) {
        rules['surface']!.add(location);
      }
      if (surfaceRule && _showDialog.hasMatch(line)) {
        rules['showDialog']!.add(location);
      }
      if (_elevated.hasMatch(line)) rules['elevatedButton']!.add(location);
      if (path != 'lib/core/widgets/tap_target.dart' &&
          _gestureDetector.hasMatch(line)) {
        rules['gestureDetector']!.add(location);
      }
      if (_retiredTextRole.hasMatch(line)) {
        rules['retiredTextRole']!.add(location);
      }
      if (_fontWeight.hasMatch(line)) rules['fontWeight']!.add(location);
      if (_effect.hasMatch(line)) rules['effect']!.add(location);
      if (_spacingAsSize.hasMatch(line)) {
        rules['spacingAsSize']!.add(location);
      }
      if (_layoutArgument.hasMatch(line) &&
          !_notLayout.hasMatch(line) &&
          !_radius.hasMatch(line) &&
          _number
              .allMatches(line)
              .any((match) => double.parse(match.group(1)!) > 2)) {
        rules['layoutNumber']!.add(location);
      }
    }
    if (lines.length > _maxFileLines) {
      rules['fileLength']!.add('${lines.length} lines');
    }
    found[path] = rules;
  }
  return found;
}

/// The line without a trailing `//` comment (URLs inside strings aside).
String _stripComment(String line) {
  final index = line.indexOf(RegExp(r'(?<![:"' "'" r'])//'));
  return index < 0 ? line : line.substring(0, index);
}

/// Hand-written Dart outside the token definitions in `lib/core/theme/`.
bool _isHandWrittenUi(String path) =>
    path.endsWith('.dart') &&
    !path.endsWith('.g.dart') &&
    !path.endsWith('.freezed.dart') &&
    !path.startsWith('lib/core/theme/') &&
    !path.startsWith('lib/models/');

extension on Map<String, List<String>> {
  bool get hasViolations => values.any((lines) => lines.isNotEmpty);
}
