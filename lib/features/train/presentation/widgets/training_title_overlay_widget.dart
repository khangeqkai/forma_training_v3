import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Title shown over the chart on every training page.
///
/// [icon] is optional: structured sessions show the profile name alone.
class TrainingTitleOverlayWidget extends StatelessWidget {
  final String title;
  final IconData? icon;

  const TrainingTitleOverlayWidget({
    super.key,
    required this.title,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: AppSpacing.pageContent,
      left: 0,
      right: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.pageContent,
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                color: Theme.of(context).colorScheme.onSurface,
                size: AppIconSizes.lg,
              ),
              const SizedBox(
                  width: AppSpacing.md),
            ],
            Flexible(
              // One line: the hand boxes sit right under it, so a long
              // workout name is cut short instead of wrapping onto them
              child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}