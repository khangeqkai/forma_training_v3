import 'package:flutter/material.dart';
import '../../../../core/constants/app_strings.dart';
import '../train_strings.dart';

/// The workout's name at the top of an expanded card, given the full width.
class TrainingProfileCardHeader extends StatelessWidget {
  final String name;

  const TrainingProfileCardHeader({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Text(
      name,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// Edit, Copy and Delete under the Start button, labelled, Delete last and
/// in the error colour.
class TrainingProfileCardActions extends StatelessWidget {
  final VoidCallback? onEdit;
  final VoidCallback? onCopy;
  final VoidCallback? onDelete;

  const TrainingProfileCardActions({
    super.key,
    this.onEdit,
    this.onCopy,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    return Row(
      children: [
        if (onEdit != null)
          Expanded(
            child: TextButton(
              onPressed: onEdit,
              child: const Text(AppStrings.edit),
            ),
          ),
        if (onCopy != null)
          Expanded(
            child: TextButton(
              onPressed: onCopy,
              child: const Text(TrainStrings.copy),
            ),
          ),
        if (onDelete != null)
          Expanded(
            child: TextButton(
              onPressed: onDelete,
              style: TextButton.styleFrom(foregroundColor: error),
              child: const Text(TrainStrings.delete),
            ),
          ),
      ],
    );
  }
}
