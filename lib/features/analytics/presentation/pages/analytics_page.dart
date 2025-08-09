import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../shared/widgets/pair_device_button.dart';
import '../widgets/max_pull_sessions_card.dart';
import 'temporal_data_chart_page.dart';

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
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                      
                      // Max Pull Sessions Card
                      MaxPullSessionsCard(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const TemporalDataChartPage(),
                            ),
                          );
                        },
                      ),
                      
                      SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                      
                      // Placeholder for future analytics cards
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(
                            ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.trending_up,
                                size: ResponsiveUtils.responsiveIconSize(context, 48),
                                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                              ),
                              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                              Text(
                                'Progress Tracking',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                              Text(
                                'Coming Soon',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                      
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(
                            ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.insights,
                                size: ResponsiveUtils.responsiveIconSize(context, 48),
                                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                              ),
                              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                              Text(
                                'Performance Insights',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                              Text(
                                'Coming Soon',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      // Bottom padding for navigation bar
                      SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 100)),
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
