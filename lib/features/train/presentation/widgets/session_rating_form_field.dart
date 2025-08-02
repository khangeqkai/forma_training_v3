import 'package:flutter/material.dart';
import '../../domain/entities/session_rating_entity.dart';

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

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: colorScheme.surface.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          hasValue ? value!.displayName : hint,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: hasValue
                    ? colorScheme.primary
                    : colorScheme.primary.withValues(alpha: 0.6),
                fontSize: 16,
              ),
        ),
      ),
    );
  }
}