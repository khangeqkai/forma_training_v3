import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/training_common_enums.dart';
import '../train_strings.dart';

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
        color: Theme.of(context).colorScheme.surface.withValues(alpha: AppOpacity.x10),
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.responsiveBorderRadius(
              context, AppBorderRadius.sm),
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
                    .withValues(alpha: AppOpacity.x70),
                size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
              ),
              SizedBox(
                  width: ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.sm)),
              Text(
                TrainStrings.targetHands,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: AppOpacity.x60),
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
                            context, AppBorderRadius.sm),
                      ),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          vertical: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.md),
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.accent
                              : Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: AppOpacity.x05),
                          borderRadius: BorderRadius.circular(
                            ResponsiveUtils.responsiveBorderRadius(
                                context, AppBorderRadius.sm),
                          ),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.accent
                                : Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withValues(alpha: AppOpacity.x20),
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
                                          .withValues(alpha: AppOpacity.x80),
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