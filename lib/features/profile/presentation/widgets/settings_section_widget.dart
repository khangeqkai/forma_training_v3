import 'package:flutter/material.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/widgets/glass_card.dart';

class SettingsSectionWidget extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const SettingsSectionWidget({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: AppEdgeInsets.horizontalSm,
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        AppSizedBox.heightSm,
        GlassCard(
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }
}