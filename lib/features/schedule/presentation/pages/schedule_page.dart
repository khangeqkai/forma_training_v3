import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';

class SchedulePage extends ConsumerWidget {
  const SchedulePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          'Schedule',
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
              Icons.schedule,
              size: ResponsiveUtils.responsiveIconSize(context, 80),
              color:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
            ),
            AppSizedBox.heightMd,
            Text(
              'Schedule',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize:
                        (Theme.of(context).textTheme.headlineMedium?.fontSize ??
                                28) *
                            ResponsiveUtils.responsiveFontScale(context),
                  ),
            ),
            AppSizedBox.heightSm,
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
