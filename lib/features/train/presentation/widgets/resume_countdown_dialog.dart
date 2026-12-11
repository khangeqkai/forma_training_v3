import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../train_strings.dart';
import '../../../../core/widgets/glass_dialog_route.dart';

/// Dialog that shows a countdown (3, 2, 1) before resuming training
class ResumeCountdownDialog extends StatefulWidget {
  final VoidCallback onComplete;
  final int startCount;

  const ResumeCountdownDialog({
    super.key,
    required this.onComplete,
    this.startCount = 3,
  });

  @override
  State<ResumeCountdownDialog> createState() => _ResumeCountdownDialogState();
}

class _ResumeCountdownDialogState extends State<ResumeCountdownDialog> {
  /// Diameter of the circle holding the countdown number.
  static const double _countdownDiameter = 120;

  late int _currentCount;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _currentCount = widget.startCount;
    _startCountdown();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_currentCount > 1) {
        setState(() {
          _currentCount--;
        });
      } else {
        timer.cancel();
        // Close dialog and call completion callback
        if (mounted) {
          Navigator.of(context).pop();
          widget.onComplete();
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Prevent dismissal
      child: GlassDialog(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                TrainStrings.resumingTraining,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
              const SizedBox(height: AppSpacing.xl),
              // Countdown number with animation
              TweenAnimationBuilder<double>(
                key: ValueKey(_currentCount),
                tween: Tween(begin: 0.5, end: 1.0),
                duration: const Duration(milliseconds: 300),
                curve: Curves.elasticOut,
                builder: (context, scale, child) {
                  return Transform.scale(
                    scale: scale,
                    child: Container(
                      width: _countdownDiameter,
                      height: _countdownDiameter,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Theme.of(context).colorScheme.primary,
                            Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x60),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: AppOpacity.x40),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          '$_currentCount',
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                color: Theme.of(context).colorScheme.onPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                TrainStrings.getReady,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x70),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Show the resume countdown dialog
Future<void> showResumeCountdown(BuildContext context, VoidCallback onComplete) async {
  await showGlassDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => ResumeCountdownDialog(onComplete: onComplete),
  );
}
