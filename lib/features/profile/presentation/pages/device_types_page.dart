import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/widgets/consistent_back_button.dart';

class DeviceTypesPage extends ConsumerWidget {
  const DeviceTypesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                    vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                  ),
                  child: Row(
                    children: [
                      SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 56)), // Space for back button
                      Expanded(
                        child: Text(
                          'Type of Devices',
                          style: TextStyle(
                            fontSize: (theme.textTheme.headlineMedium?.fontSize ?? 24) *
                                ResponsiveUtils.responsiveFontScale(context),
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 56)),
                    ],
                  ),
                ),
                
                // Content
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(
                        ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.devices_outlined,
                            size: ResponsiveUtils.responsiveIconSize(context, 64),
                            color: theme.colorScheme.primary,
                          ),
                          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                          Text(
                            'Device Types',
                            style: TextStyle(
                              fontSize: (theme.textTheme.headlineSmall?.fontSize ?? 20) *
                                  ResponsiveUtils.responsiveFontScale(context),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                          Text(
                            'This page will display different types of training devices',
                            style: TextStyle(
                              fontSize: (theme.textTheme.bodyLarge?.fontSize ?? 16) *
                                  ResponsiveUtils.responsiveFontScale(context),
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xl)),
                          Container(
                            padding: EdgeInsets.all(
                              ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Coming Soon',
                              style: TextStyle(
                                fontSize: (theme.textTheme.bodyMedium?.fontSize ?? 14) *
                                    ResponsiveUtils.responsiveFontScale(context),
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const StandardizedBackButton(),
        ],
      ),
    );
  }
}