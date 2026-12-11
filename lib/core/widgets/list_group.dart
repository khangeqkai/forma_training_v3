import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'glass_card.dart';

/// A list of related rows on one frosted card, split by hairlines, with an
/// optional small caption above it ("Training", "Account"). Menus, settings
/// and saved items are built from these, never from one card per row.
class ListGroup extends StatelessWidget {
  const ListGroup({super.key, this.label, required this.children});

  final String? label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        rows.add(Container(
          height: AppBorderWidth.hairline,
          color: primary.withValues(alpha: AppOpacity.x10),
        ));
      }
      rows.add(children[i]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Padding(
            padding: AppEdgeInsets.horizontalSm,
            child: Text(
              label!,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: primary.withValues(alpha: AppOpacity.x70),
                  fontWeight: FontWeight.w600),
            ),
          ),
          AppSizedBox.heightSm,
        ],
        GlassCard(
          width: double.infinity,
          padding: AppEdgeInsets.horizontalMd,
          child: Column(mainAxisSize: MainAxisSize.min, children: rows),
        ),
      ],
    );
  }
}

/// One row of a [ListGroup]: an optional [icon] (or [leading]), a `titleMedium`
/// [title] with an optional quiet [subtitle], then [trailing]. A tappable row
/// with no trailing shows a chevron. [destructive] paints icon and title in
/// the error colour (delete account).
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.leading,
    this.trailing,
    this.onTap,
    this.destructive = false,
    this.showChevron,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  /// Defaults to true when the row is tappable and has no [trailing].
  final bool? showChevron;

  static const double _minHeight = AppComponentHeights.buttonLarge;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final color = destructive ? colorScheme.error : colorScheme.primary;
    final chevron = showChevron ?? (onTap != null && trailing == null);
    final lead = leading ??
        (icon == null
            ? null
            : Icon(icon,
                color: color,
                size: ResponsiveUtils.responsiveIconSize(
                    context, AppIconSizes.md)));

    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _minHeight),
      child: Padding(
        padding: AppEdgeInsets.verticalSm,
        child: Row(
          children: [
            if (lead != null) ...[lead, AppSizedBox.widthMd],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(color: color),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.primary
                              .withValues(alpha: AppOpacity.x70)),
                    ),
                ],
              ),
            ),
            if (trailing != null) ...[AppSizedBox.widthSm, trailing!],
            if (chevron)
              Icon(Icons.chevron_right,
                  color: colorScheme.primary.withValues(alpha: AppOpacity.x50),
                  size: ResponsiveUtils.responsiveIconSize(
                      context, AppIconSizes.md)),
          ],
        ),
      ),
    );

    if (onTap == null) return row;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(onTap: onTap, child: row),
    );
  }
}
