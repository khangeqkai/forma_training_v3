import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';

/// Reusable glass card widget for calibration UI components
class CalibrationGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;

  const CalibrationGlassCard({
    super.key,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
style: GlassCardStyle.tinted,
borderRadius: AppBorderRadius.md,
padding: padding ?? AppEdgeInsets.md,
child: child,
);
  }
}