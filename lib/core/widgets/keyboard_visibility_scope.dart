import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Tells descendants whether the on-screen keyboard is showing.
///
/// Natively the platform reports the keyboard as a bottom view inset. Phone
/// browsers report nothing: they shorten the page instead. So on web the
/// keyboard counts as showing while a text field has focus and the page is
/// clearly shorter than it was before that field was focused. (Focus alone is
/// not enough: a desktop browser focuses fields without any on-screen
/// keyboard.)
///
/// Ask with [KeyboardVisibilityScope.isVisible] instead of reading
/// `MediaQuery.viewInsets` directly, so the answer is right in both worlds.
class KeyboardVisibilityScope extends StatefulWidget {
  const KeyboardVisibilityScope({required this.child, super.key});

  final Widget child;

  /// Whether the on-screen keyboard is showing. Rebuilds the caller when the
  /// answer changes.
  static bool isVisible(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_KeyboardVisibility>();
    assert(scope != null, 'No KeyboardVisibilityScope above this context');
    return scope!.isVisible;
  }

  @override
  State<KeyboardVisibilityScope> createState() =>
      _KeyboardVisibilityScopeState();
}

class _KeyboardVisibilityScopeState extends State<KeyboardVisibilityScope> {
  /// The page must lose at least this much height to count as a keyboard;
  /// browser toolbars sliding in and out change it by less.
  static const double _minKeyboardHeight = 120;

  bool _isTextFieldFocused = false;
  Size? _sizeBeforeFocus;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      FocusManager.instance.addListener(_handleFocusChanged);
    }
  }

  @override
  void dispose() {
    if (kIsWeb) {
      FocusManager.instance.removeListener(_handleFocusChanged);
    }
    super.dispose();
  }

  void _handleFocusChanged() {
    final focusedContext = FocusManager.instance.primaryFocus?.context;
    final isTextFieldFocused =
        focusedContext?.findAncestorWidgetOfExactType<EditableText>() != null;
    if (isTextFieldFocused != _isTextFieldFocused) {
      setState(() => _isTextFieldFocused = isTextFieldFocused);
    }
  }

  bool _isWebKeyboardVisible(Size size) {
    final before = _sizeBeforeFocus;
    if (!_isTextFieldFocused || before == null || before.width != size.width) {
      // No field focused, or the window itself changed (rotation, resize):
      // this is the full page size to compare against later.
      _sizeBeforeFocus = size;
      return false;
    }
    return before.height - size.height >= _minKeyboardHeight;
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isVisible = kIsWeb
        ? _isWebKeyboardVisible(mediaQuery.size)
        : mediaQuery.viewInsets.bottom > 0;
    return _KeyboardVisibility(isVisible: isVisible, child: widget.child);
  }
}

class _KeyboardVisibility extends InheritedWidget {
  const _KeyboardVisibility({required this.isVisible, required super.child});

  final bool isVisible;

  @override
  bool updateShouldNotify(_KeyboardVisibility oldWidget) =>
      isVisible != oldWidget.isVisible;
}
