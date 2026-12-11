import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/data_rows.dart';
import '../../../../core/widgets/glass_card.dart';

/// One row of the sessions list, the same for max pulls and workouts: a
/// title with one quiet line under it, the lead number at the right, then a
/// chevron. Height follows the content. Deleting happens on the detail page,
/// not here.
class SessionListRow extends StatelessWidget {
  const SessionListRow({
    super.key,
    required this.title,
    required this.detail,
    required this.leadValue,
    this.leadUnit,
    required this.leadLabel,
    required this.onTap,
  });

  final String title;

  /// "9 Dec · Due True Edge · Moderate".
  final String detail;
  final String leadValue;
  final String? leadUnit;
  final String leadLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final primary = Theme.of(context).colorScheme.primary;
    return GlassCard(
      width: double.infinity,
      padding: const EdgeInsets.all(
          AppSpacing.md),
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium
                      ?.copyWith(color: primary, ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall
                      ?.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          LeadValue(value: leadValue, unit: leadUnit, label: leadLabel),
          const SizedBox(width: AppSpacing.xs),
          Icon(
            Icons.chevron_right,
            color: primary.withValues(alpha: AppOpacity.x50),
            size: AppIconSizes.md,
          ),
        ],
      ),
    );
  }
}
