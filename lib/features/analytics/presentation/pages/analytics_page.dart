import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';

class AnalyticsPage extends ConsumerWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          'Analytics',
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontSize: (Theme.of(context).textTheme.titleLarge?.fontSize ?? 22) *
                ResponsiveUtils.responsiveFontScale(context),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Center(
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
    );
  }
}
