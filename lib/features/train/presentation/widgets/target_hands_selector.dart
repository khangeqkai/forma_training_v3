import 'package:flutter/material.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/training_common_enums.dart';

class TargetHandsSelector extends StatelessWidget {
  final TargetHands selectedTargetHands;
  final Function(TargetHands) onTargetHandsChanged;

  const TargetHandsSelector({
    super.key,
    required this.selectedTargetHands,
    required this.onTargetHandsChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(
              context, AppBorderRadius.medium),
        ),
      ),
      padding: EdgeInsets.all(
        ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.pan_tool,
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.7),
                size: ResponsiveUtils.responsiveIconSize(context, 20),
              ),
              SizedBox(
                  width: ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.sm)),
              Text(
                'Target Hands',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.6),
                      fontSize:
                          GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
                      height: GridTypography.height14,
                    ),
              ),
            ],
          ),
          SizedBox(
              height:
                  ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
          Row(
            children: TargetHands.values.map((targetHand) {
              final isSelected = selectedTargetHands == targetHand;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.xs),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => onTargetHandsChanged(targetHand),
                      borderRadius: BorderRadius.circular(
                        ResponsiveUtils.responsiveBorderRadius(
                            context, AppBorderRadius.medium),
                      ),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          vertical: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.smMd),
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Theme.of(context).colorScheme.secondaryContainer
                              : Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(
                            ResponsiveUtils.responsiveBorderRadius(
                                context, AppBorderRadius.medium),
                          ),
                          border: Border.all(
                            color: isSelected
                                ? Theme.of(context)
                                    .colorScheme
                                    .secondaryContainer
                                : Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withValues(alpha: 0.2),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            targetHand.displayName,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: isSelected
                                      ? Theme.of(context).colorScheme.primary
                                      : Theme.of(context)
                                          .colorScheme
                                          .primary
                                          .withValues(alpha: 0.8),
                                  fontSize: GridTypography.size14 *
                                      ResponsiveUtils.responsiveFontScale(
                                          context),
                                  height: GridTypography.height14,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}