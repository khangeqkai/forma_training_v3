import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Name and edit, copy and delete buttons at the top of an expanded profile card.
class TrainingProfileCardHeader extends StatelessWidget {
  final String name;
  final VoidCallback? onEdit;
  final VoidCallback? onCopy;
  final VoidCallback? onDelete;

  const TrainingProfileCardHeader({
    super.key,
    required this.name,
    this.onEdit,
    this.onCopy,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        // Show edit, copy, and delete buttons
        if (onCopy != null || onEdit != null || onDelete != null) ...[
          SizedBox(
              width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
          Row(
            children: [
              if (onEdit != null)
                _ActionButton(
                  icon: Icons.edit_outlined,
                  color: colorScheme.primary,
                  onTap: onEdit,
                ),
              if (onCopy != null) ...[
                SizedBox(
                    width: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.xs)),
                _ActionButton(
                  icon: Icons.content_copy,
                  color: colorScheme.primary,
                  onTap: () {
                    onCopy?.call();
                  },
                ),
              ],
              if (onDelete != null) ...[
                SizedBox(
                    width: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.xs)),
                _ActionButton(
                  icon: Icons.delete_outline,
                  color: colorScheme.error,
                  onTap: () {
                    onDelete?.call();
                  },
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(
      ResponsiveUtils.responsiveBorderRadius(context, AppBorderRadius.sm),
    );
    final boxSize = ResponsiveUtils.responsiveIconSize(
        context, AppComponentHeights.buttonLarge);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onTapDown: (_) {}, // Prevent event bubbling
        borderRadius: radius,
        child: Container(
          width: boxSize,
          height: boxSize,
          decoration: BoxDecoration(
            color: color.withValues(alpha: AppOpacity.x10),
            borderRadius: radius,
          ),
          child: Icon(
            icon,
            color: color,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
          ),
        ),
      ),
    );
  }
}
