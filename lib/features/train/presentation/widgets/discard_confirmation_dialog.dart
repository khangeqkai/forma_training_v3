import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/theme_provider.dart';

class DiscardConfirmationDialog extends StatelessWidget {
  const DiscardConfirmationDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
            child: Container(
              constraints: const BoxConstraints(
                maxWidth: 450,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colorScheme.primaryContainer.withValues(alpha: 0.9),
                    colorScheme.secondary.withValues(alpha: 0.9),
                  ],
                ),
                borderRadius: BorderRadius.circular(25),
                border: GradientBoxBorder(
                  gradient: LinearGradient(
                    colors: [
                      colorScheme.primary.withValues(alpha: 0.5),
                      colorScheme.secondaryContainer.withValues(alpha: 0.5),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  width: 2,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header with Warning Icon
                    Container(
                      padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.md)),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colorScheme.error.withValues(alpha: 0.2),
                            colorScheme.errorContainer.withValues(alpha: 0.2),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.warning_amber_rounded,
                        color: colorScheme.error,
                        size: ResponsiveUtils.responsiveIconSize(context, 32),
                      ),
                    ),

                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.lg)),

                    // Title
                    Text(
                      'Discard Changes?',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: colorScheme.onSurface,
                                fontWeight: FontWeight.bold,
                                fontSize: (Theme.of(context)
                                            .textTheme
                                            .headlineSmall
                                            ?.fontSize ??
                                        20) *
                                    ResponsiveUtils.responsiveFontScale(
                                        context),
                              ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.md)),

                    // Description
                    Text(
                      'You have unsaved changes. Are you sure you want to discard them?',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.8),
                            fontSize: (Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.fontSize ??
                                    14) *
                                ResponsiveUtils.responsiveFontScale(context),
                          ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.lg)),

                    // Action buttons
                    Row(
                      children: [
                        // Cancel button
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                vertical: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.md),
                              ),
                            ),
                            child: const Text('Cancel'),
                          ),
                        ),

                        SizedBox(
                            width: ResponsiveUtils.responsiveSpacing(
                                context, AppSpacing.md)),

                        // Discard button
                        Expanded(
                          child: FilledButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            style: FilledButton.styleFrom(
                              backgroundColor: colorScheme.error,
                              foregroundColor: colorScheme.onError,
                              padding: EdgeInsets.symmetric(
                                vertical: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.md),
                              ),
                            ),
                            child: const Text('Discard'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
