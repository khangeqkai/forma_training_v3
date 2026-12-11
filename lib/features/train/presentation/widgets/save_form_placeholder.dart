import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/insight_placeholder.dart';

/// A save page's form while the body weight loads: the field names and
/// boxes where the form's fields will be, scrolling with the page's own
/// padding. [withHandBoxes] adds the max pull page's two hand boxes above
/// the fields.
class SaveFormPlaceholder extends StatelessWidget {
  const SaveFormPlaceholder({
    super.key,
    this.fieldCount = 4,
    this.withHandBoxes = false,
  });

  final int fieldCount;
  final bool withHandBoxes;

  /// Width of a field's name.
  static const double _labelWidth = 96;

  @override
  Widget build(BuildContext context) {
    final label = Theme.of(context).textTheme.labelMedium!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageContent),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (withHandBoxes) ...[
            const InsightPlaceholder.handBoxes(),
            const SizedBox(height: AppSpacing.md),
          ],
          InsightPlaceholder(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < fieldCount; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.md),
                  PlaceholderText(label, width: _labelWidth),
                  const SizedBox(height: AppSpacing.xs),
                  const PlaceholderBox(
                    height: AppComponentHeights.inputField,
                    radius: AppBorderRadii.md,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
