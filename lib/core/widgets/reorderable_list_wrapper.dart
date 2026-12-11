import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

/// Reusable wrapper for ReorderableListView with custom drag feedback
///
/// **Problem Solved:**
/// - Eliminates Flutter's default black highlight when dragging items
/// - Prevents feedback area from being larger than the card itself
/// - Provides consistent themed drag visuals across all reorderable lists
///
/// **Features:**
/// - Custom themed drag feedback with blur, shadow, and scale animation
/// - Configurable drag opacity and scale
/// - Respects app's border radius and theme colors
/// - Reusable across different list types (training profiles, templates, etc.)
///
/// **Usage:**
/// ```dart
/// ReorderableListWrapper<TrainingProfileEntity>(
///   items: profiles,
///   itemBuilder: (context, profile, index) {
///     return MyCard(
///       key: ValueKey(profile.id), // IMPORTANT: Must have unique key
///       profile: profile,
///     );
///   },
///   onReorder: (oldIndex, newIndex) { /* handle reorder */ },
///   itemPadding: (context, index) => EdgeInsets.only(bottom: 16),
/// )
/// ```
///
/// **Key Points:**
/// - Each item MUST have a unique Key (typically ValueKey)
/// - The key is returned from itemBuilder, not from wrapper
/// - Use itemPadding callback for custom spacing between items
class ReorderableListWrapper<T> extends StatelessWidget {
  /// List of items to display
  final List<T> items;

  /// Builder for individual items
  /// Must return a widget with a unique Key (typically ValueKey)
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Callback when items are reordered
  final void Function(int oldIndex, int newIndex) onReorder;

  /// Optional padding between items
  final EdgeInsetsGeometry Function(BuildContext context, int index)? itemPadding;

  /// Optional custom drag feedback builder
  /// If null, uses themed default feedback
  final Widget Function(BuildContext context, T item, int index)? feedbackBuilder;

  /// Whether to shrink wrap the list
  final bool shrinkWrap;

  /// Physics for the list
  final ScrollPhysics? physics;

  /// Optional header widget shown before the list
  final Widget? header;

  /// Opacity of the dragging item feedback (0.0 to 1.0)
  final double dragOpacity;

  /// Scale factor of the dragging item (1.0 = normal size, 1.05 = 5% larger)
  final double dragScale;

  const ReorderableListWrapper({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.onReorder,
    this.itemPadding,
    this.feedbackBuilder,
    this.shrinkWrap = false,
    this.physics,
    this.header,
    this.dragOpacity = 0.9,
    this.dragScale = 1.02,
  });

  @override
  Widget build(BuildContext context) {
    return ReorderableListView.builder(
      shrinkWrap: shrinkWrap,
      physics: physics,
      header: header,
      itemCount: items.length,
      onReorder: onReorder,
      // A tick in the hand when a long press lifts the item to move it
      onReorderStart: (_) => HapticFeedback.mediumImpact(),
      // Flutter's default differs by platform: long-press-to-drag on mobile,
      // but on desktop (including desktop browsers) it overlays its own drag
      // handle icon on every item, which duplicates and misaligns with the
      // handles the cards already draw. Use long-press-to-drag everywhere.
      buildDefaultDragHandles: false,
      proxyDecorator: (child, index, animation) {
        return _buildDragFeedback(context, child, index, animation);
      },
      itemBuilder: (context, index) {
        final item = items[index];
        final widget = itemBuilder(context, item, index);

        return ReorderableDelayedDragStartListener(
          key: widget.key,
          index: index,
          child: itemPadding != null
              ? Padding(
                  padding: itemPadding!(context, index),
                  child: widget,
                )
              : widget,
        );
      },
    );
  }

  /// Builds themed drag feedback that matches the app's design
  Widget _buildDragFeedback(
    BuildContext context,
    Widget child,
    int index,
    Animation<double> animation,
  ) {
    // If custom feedback builder provided, use it
    if (feedbackBuilder != null) {
      return feedbackBuilder!(context, items[index], index);
    }

    // Default themed feedback
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final elevationTween = Tween<double>(begin: 0, end: 8);
        final scaleTween = Tween<double>(begin: 1.0, end: dragScale);

        return Transform.scale(
          scale: scaleTween.evaluate(animation),
          child: Material(
            elevation: elevationTween.evaluate(animation),
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(
              AppBorderRadius.lg,
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(
                  AppBorderRadius.lg,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x20),
                    blurRadius: AppShadow.raisedBlur,
                    offset: AppShadow.raisedOffset,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(
                  AppBorderRadius.lg,
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Opacity(
                    opacity: dragOpacity,
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: child,
    );
  }
}

/// Simple wrapper for basic use cases with default padding
class SimpleReorderableList<T> extends StatelessWidget {
  final List<T> items;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final void Function(int oldIndex, int newIndex) onReorder;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  const SimpleReorderableList({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.onReorder,
    this.shrinkWrap = false,
    this.physics,
  });

  @override
  Widget build(BuildContext context) {
    return ReorderableListWrapper<T>(
      items: items,
      itemBuilder: itemBuilder,
      onReorder: onReorder,
      shrinkWrap: shrinkWrap,
      physics: physics,
      itemPadding: (context, index) => EdgeInsets.only(
        bottom: index < items.length - 1
            ? AppSpacing.md
            : 0,
      ),
    );
  }
}
