import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../shared/widgets/pair_device_button.dart';

class AnalyticsPage extends ConsumerWidget {
  const AnalyticsPage({super.key});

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
                      'Analytics',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: Theme.of(context).textTheme.headlineSmall!.fontSize! *
                            ResponsiveUtils.responsiveFontScale(context),
                        height: 1.0,
                      ),
                    ),
                  ),

                  SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.smMd)),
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
                        Icons.query_stats,
                        size: ResponsiveUtils.responsiveIconSize(context, 80),
                        color:
                            Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                      ),
                      SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 16)),
                      Text(
                        'Analytics',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontSize:
                                  (Theme.of(context).textTheme.headlineMedium?.fontSize ??
                                          28) *
                                      ResponsiveUtils.responsiveFontScale(context),
                            ),
                      ),
                      SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 8)),
                      Text(
                        'Coming Soon',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: 0.8),
                              fontSize:
                                  (Theme.of(context).textTheme.bodyLarge?.fontSize ??
                                          16) *
                                      ResponsiveUtils.responsiveFontScale(context),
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
