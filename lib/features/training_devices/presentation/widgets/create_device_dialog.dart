import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../controllers/training_device_controller.dart';

class CreateDeviceDialog extends ConsumerStatefulWidget {
  final VoidCallback onUpdate;

  const CreateDeviceDialog({
    super.key,
    required this.onUpdate,
  });

  @override
  ConsumerState<CreateDeviceDialog> createState() => _CreateDeviceDialogState();
}

class _CreateDeviceDialogState extends ConsumerState<CreateDeviceDialog> {
  late TextEditingController _nameController;
  double _currentSize = 20.0; // Default size
  Color _selectedColor = const Color(0xFFE53E3E); // Default to first color (Bright Red)
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return AlertDialog(
      title: const Text('Create New Device'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Name field
            Text(
              'Device Name',
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                hintText: 'Enter device name',
                border: OutlineInputBorder(),
              ),
              maxLength: 32,
            ),
            const SizedBox(height: 16),
            
            // Size field
            Text(
              'Size: ${_currentSize.toInt()}mm',
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Slider(
              value: _currentSize,
              min: 1.0,
              max: 150.0,
              divisions: 149,
              onChanged: (value) {
                setState(() {
                  _currentSize = value;
                });
              },
            ),
            const SizedBox(height: 16),
            
            // Color picker
            Text(
              'Color',
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                // Row 1: Bold primary colors
                const Color(0xFFE53E3E), // Bright Red
                const Color(0xFF3182CE), // Strong Blue
                const Color(0xFF38A169), // Fresh Green
                const Color(0xFFDD6B20), // Vivid Orange
                const Color(0xFF805AD5), // Purple
                // Row 2: Distinct secondary colors
                const Color(0xFF319795), // Teal
                const Color(0xFFD53F8C), // Hot Pink
                const Color(0xFFD69E2E), // Golden Yellow
                const Color(0xFF4C51BF), // Indigo
                const Color(0xFF00B5D8), // Bright Cyan
                // Row 3: Deep rich colors
                const Color(0xFF9F7AEA), // Light Purple
                const Color(0xFF68D391), // Light Green
                const Color(0xFFFC8181), // Light Red/Coral
                const Color(0xFF63B3ED), // Sky Blue
                const Color(0xFF8B4513), // Saddle Brown
                // Row 4: Unique distinctive colors
                const Color(0xFF2D3748), // Dark Gray
                const Color(0xFF744210), // Dark Bronze
                const Color(0xFF553C9A), // Deep Violet
                const Color(0xFF065F46), // Dark Emerald
                const Color(0xFF92400E), // Dark Amber
              ].map((color) {
                final isSelected = _selectedColor == color;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedColor = color;
                    });
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(color: theme.colorScheme.primary, width: 3)
                          : null,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        // Cancel button
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        // Create button
        ElevatedButton(
          onPressed: _isLoading ? null : _createDevice,
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Create'),
        ),
      ],
    );
  }

  void _createDevice() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showErrorSnackBar('Device name cannot be empty');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final currentUser = ref.read(currentUserProvider);
      if (currentUser == null) {
        _showErrorSnackBar('User not authenticated');
        return;
      }

      final success = await ref
          .read(trainingDeviceControllerProvider.notifier)
          .createDevice(
            userId: currentUser.id,
            nickname: name,
            sizeMm: _currentSize,
            color: _selectedColor,
          );

      if (mounted) {
        if (success) {
          Navigator.of(context).pop();
          widget.onUpdate();
          _showSuccessSnackBar('Device created successfully');
        } else {
          final error = ref.read(trainingDeviceControllerProvider).error;
          _showErrorSnackBar(error ?? 'Failed to create device');
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Failed to create device: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}