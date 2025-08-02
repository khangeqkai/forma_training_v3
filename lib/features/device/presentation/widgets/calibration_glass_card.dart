import 'package:flutter/material.dart';
import 'dart:ui';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/spacing.dart';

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
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppBorderRadius.large),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.glassOverlay,
            borderRadius: BorderRadius.circular(AppBorderRadius.large),
          ),
          child: Padding(
            padding: padding ?? AppEdgeInsets.md,
            child: child,
          ),
        ),
      ),
    );
  }
}