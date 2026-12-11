import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'dialog_icon_badge.dart';
import 'glass_card.dart';

/// A calm, centred card for a normal "nothing here yet" state (no device
/// connected, no sessions): icon badge, title, one sentence and at most one
/// action. A normal state is never shown in error colours; real failures
/// keep their error message and retry.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;

  /// One button, usually a [FilledButton].
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final primary = Theme.of(context).colorScheme.primary;
    return GlassCard(
      width: double.infinity,
      padding: EdgeInsets.all(
          ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DialogIconBadge(icon),
          AppSizedBox.heightMd,
          Text(
            title,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(
                color: primary, fontWeight: FontWeight.w600),
          ),
          AppSizedBox.heightSm,
          Text(
            message,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium
                ?.copyWith(color: primary.withValues(alpha: AppOpacity.x70)),
          ),
          if (action != null) ...[AppSizedBox.heightLg, action!],
        ],
      ),
    );
  }
}
