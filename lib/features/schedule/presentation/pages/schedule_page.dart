import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/pair_device_button.dart';

class SchedulePage extends ConsumerWidget {
  const SchedulePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.pageContent)),

              // Header section with title and pair device button
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title - give it more space
                  Expanded(
                    child: Text(
                      AppStrings.schedule,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),

                  SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                  // Pair Device button
                  const PairDeviceButton(),
                ],
              ),

              // Content section
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.schedule,
                        size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.xxxl),
                        color:
                            Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x70),
                      ),
                      AppSizedBox.heightMd,
                      Text(
                        AppStrings.schedule,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                      AppSizedBox.heightSm,
                      Text(
                        AppStrings.comingSoon,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: AppOpacity.x80),
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
