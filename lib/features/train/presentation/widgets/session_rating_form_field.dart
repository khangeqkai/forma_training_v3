import 'package:flutter/material.dart';
import '../../domain/entities/session_rating_entity.dart';
import '../../../../core/widgets/form_field_surface.dart';
import '../../../../core/theme/typography.dart';

class SessionRatingFormField extends StatelessWidget {
  final String hint;
  final SessionRating? value;
  final VoidCallback? onTap;

  const SessionRatingFormField({
    super.key,
    required this.hint,
    this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasValue = value != null;

    return FormFieldSurface(
      onTap: onTap,
      child: Text(
        hasValue ? value!.displayName : hint,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: hasValue
                  ? colorScheme.primary
                  : colorScheme.primary.withValues(alpha: 0.6),
              fontSize: GridTypography.size16,
              height: GridTypography.height16,
            ),
      ),
    );
  }
}