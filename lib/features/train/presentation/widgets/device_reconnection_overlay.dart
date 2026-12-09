import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../train_strings.dart';

/// Overlay widget shown when device needs to be reconnected during training resume
class DeviceReconnectionOverlay extends StatelessWidget {
  final String? deviceName;

  const DeviceReconnectionOverlay({
    super.key,
    this.deviceName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.scrim.withValues(alpha: AppOpacity.x80),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Pulsing connection icon
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.8, end: 1.2),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeInOut,
              builder: (context, scale, child) {
                return Transform.scale(
                  scale: scale,
                  child: Icon(
                    Icons.bluetooth_searching,
                    size: AppIconSizes.xxl,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                );
              },
              onEnd: () {
                // Loop the animation by rebuilding
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              TrainStrings.deviceDisconnected,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              deviceName != null
                  ? TrainStrings.reconnectDevice(deviceName!)
                  : TrainStrings.reconnectYourDevice,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x70),
                  ),
            ),
            const SizedBox(height: AppSpacing.xl),
            // Animated dots
            _AnimatedDots(),
          ],
        ),
      ),
    );
  }
}

class _AnimatedDots extends StatefulWidget {
  @override
  State<_AnimatedDots> createState() => _AnimatedDotsState();
}

class _AnimatedDotsState extends State<_AnimatedDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  /// Highest number of extra dots shown after the text before it loops.
  static const int _maxDots = 3;

  late Animation<int> _dotCount;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _dotCount = StepTween(begin: 0, end: _maxDots).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _dotCount,
      builder: (context, child) {
        final dots = '.' * (_dotCount.value + 1);
        return Text(
          TrainStrings.waitingForConnection(dots),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: AppOpacity.x60),
              ),
        );
      },
    );
  }
}
