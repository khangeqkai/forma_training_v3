import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../../powersync.dart';
import '../../presentation/widgets/glassmorphic_dialog_widget.dart';

class SettingsDialogService {
  static void showNotificationsDialog(BuildContext context) {
    SnackBarService.showInfo(context, 'Notification settings will be available soon');
  }

  static void showThemeDialog(BuildContext context) {
    SnackBarService.showInfo(context, 'Theme selection will be available soon');
  }

  static void showLanguageDialog(BuildContext context) {
    SnackBarService.showInfo(context, 'Language selection will be available soon');
  }

  static void showExportDataDialog(BuildContext context) {
    SnackBarService.showInfo(context, 'Data export will be available soon');
  }

  static void showReportBugDialog(BuildContext context) {
    SnackBarService.showInfo(context, 'Bug reporting will be available soon');
  }

  static void showTermsOfServiceDialog(BuildContext context) {
    SnackBarService.showInfo(context, 'Terms of service will be available soon');
  }

  static void showPrivacyPolicyDialog(BuildContext context) {
    SnackBarService.showInfo(context, 'Privacy policy will be available soon');
  }

  static void showClearCacheDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return GlassmorphicDialogWidget(
          icon: GlassmorphicDialogWidget.createIconContainer(
            context,
            Icons.cleaning_services,
          ),
          title: 'Clear Cache',
          message: 'This will clear temporary files and may improve app performance. Continue?',
          actions: [
            GlassmorphicDialogWidget.createActionRow(context, [
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  SnackBarService.showInfo(context, 'Cache clearing will be available soon');
                },
                child: const Text('Clear'),
              ),
            ]),
          ],
        );
      },
    );
  }

  static void showAppInfoDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;
        
        return GlassmorphicDialogWidget(
          icon: GlassmorphicDialogWidget.createIconContainer(
            context,
            Icons.info_outline,
          ),
          title: 'App Information',
          message: '',
          actions: [
            Column(
              children: [
                Text(
                  'Forma Training App',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                Text(
                  'Version: 1.0.0 (Beta)',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.8),
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                Text(
                  'Build: Development',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.8),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ),
          ],
        );
      },
    );
  }

  static void showResetDatabaseDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return GlassmorphicDialogWidget(
          icon: GlassmorphicDialogWidget.createIconContainer(
            context,
            Icons.warning_rounded,
            isError: true,
          ),
          title: 'Reset Database',
          message: 'This will reset the local database to apply new schema changes. All local data will be re-synced from the server. Continue?',
          actions: [
            GlassmorphicDialogWidget.createActionRow(context, [
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => _handleDatabaseReset(context),
                child: const Text('Reset'),
              ),
            ]),
          ],
        );
      },
    );
  }

  static Future<void> _handleDatabaseReset(BuildContext context) async {
    final navigator = Navigator.of(context);
    navigator.pop();
    
    _showLoadingDialog(context);
    
    try {
      await resetDatabase();
      navigator.pop();
      if (context.mounted) {
        SnackBarService.showSuccess(
          context,
          'Database reset successfully! New schema applied.',
        );
      }
    } catch (e) {
      navigator.pop();
      if (context.mounted) {
        SnackBarService.showError(
          context,
          'Failed to reset database: $e',
        );
      }
    }
  }

  static void _showLoadingDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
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
                    maxWidth: 320,
                    minHeight: 150,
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
                    padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: colorScheme.primary),
                        SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                        Text(
                          'Resetting database...',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}