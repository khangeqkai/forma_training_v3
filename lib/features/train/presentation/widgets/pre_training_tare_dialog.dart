import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';

class PreTrainingTareDialog extends ConsumerStatefulWidget {
  final VoidCallback onContinue;
  final VoidCallback onCancel;

  const PreTrainingTareDialog({
    super.key,
    required this.onContinue,
    required this.onCancel,
  });

  @override
  ConsumerState<PreTrainingTareDialog> createState() => _PreTrainingTareDialogState();
}

class _PreTrainingTareDialogState extends ConsumerState<PreTrainingTareDialog> {
  bool _isTaring = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final trainingState = ref.watch(trainingModeControllerProvider);
    final currentValue = trainingState.currentSession?.currentValue ?? 0.0;
    final colorScheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: !_isTaring,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0), // Background blur
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5), // Dialog content blur
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: 450,
                  maxHeight: MediaQuery.of(context).size.height * 0.8,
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
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header
                      Row(
                        children: [
                          Icon(
                            Icons.balance_outlined,
                            color: colorScheme.primary,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Tare Calibration',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: colorScheme.primary,
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Instructions
                      Text(
                        'Current force reading from your device. Tap "Tare" to zero the current reading, then "Continue" to start training.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.8),
                          fontSize: 14,
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Current reading display
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: colorScheme.primary.withValues(alpha: 0.2),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Current Reading',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurface.withValues(alpha: 0.6),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  currentValue.toStringAsFixed(1),
                                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                    color: colorScheme.primary,
                                    fontSize: 48,
                                    fontWeight: FontWeight.w700,
                                    height: 1.0,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'kg',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: colorScheme.primary.withValues(alpha: 0.8),
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                
                // Error message
                if (_error != null) ...[
                  SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                    decoration: BoxDecoration(
                      color: colorScheme.errorContainer.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: colorScheme.error.withValues(alpha: 0.5),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: colorScheme.error,
                          size: 20,
                        ),
                        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                        Expanded(
                          child: Text(
                            _error!,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onErrorContainer,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                
                // Action buttons
                Row(
                  children: [
                    // Tare button
                    Expanded(
                      child: _buildTareButton(context),
                    ),
                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                    // Continue button
                    Expanded(
                      child: _buildContinueButton(context),
                    ),
                  ],
                ),
                
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                
                // Cancel button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _isTaring ? null : widget.onCancel,
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                      ),
                    ),
                    child: const Text('Cancel Training'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ))));
  }

  Widget _buildTareButton(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: _isTaring ? null : _handleTare,
        icon: _isTaring
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(colorScheme.onPrimary),
                ),
              )
            : Icon(
                Icons.balance_outlined,
                size: ResponsiveUtils.responsiveIconSize(context, 20),
              ),
        label: Text(_isTaring ? 'Taring...' : 'Tare'),
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.secondary,
          foregroundColor: colorScheme.onSecondary,
          padding: EdgeInsets.symmetric(
            vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          ),
        ),
      ),
    );
  }

  Widget _buildContinueButton(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: _isTaring ? null : widget.onContinue,
        icon: Icon(
          Icons.play_arrow_rounded,
          size: ResponsiveUtils.responsiveIconSize(context, 20),
        ),
        label: const Text('Continue'),
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          padding: EdgeInsets.symmetric(
            vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          ),
        ),
      ),
    );
  }

  Future<void> _handleTare() async {
    setState(() {
      _isTaring = true;
      _error = null;
    });

    try {
      final trainingController = ref.read(trainingModeControllerProvider.notifier);
      
      // Use the existing tare calibration method (works with any training mode)
      await trainingController.performTareCalibration();
      
      // Small delay to show tare completed state
      await Future.delayed(const Duration(milliseconds: 300));
    } catch (e) {
      setState(() {
        _error = 'Tare failed: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isTaring = false;
        });
      }
    }
  }
}