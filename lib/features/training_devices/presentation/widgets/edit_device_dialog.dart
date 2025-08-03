import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/training_device_controller.dart';
import '../../domain/entities/training_device_entity.dart';

class EditDeviceDialog extends ConsumerStatefulWidget {
  final TrainingDeviceEntity device;
  final VoidCallback onUpdate;

  const EditDeviceDialog({
    super.key,
    required this.device,
    required this.onUpdate,
  });

  @override
  ConsumerState<EditDeviceDialog> createState() => _EditDeviceDialogState();
}

class _EditDeviceDialogState extends ConsumerState<EditDeviceDialog> {
  late TextEditingController _nameController;
  late double _currentSize;
  late Color _selectedColor;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.device.nickname);
    _currentSize = widget.device.sizeMm;
    _selectedColor = widget.device.color;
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
      title: const Text('Edit Device'),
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
        // Delete button (only for non-default devices)
        if (!widget.device.isDefault)
          TextButton(
            onPressed: _isLoading ? null : _deleteDevice,
            child: Text(
              'Delete',
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        // Cancel button
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        // Save button
        ElevatedButton(
          onPressed: _isLoading ? null : _saveChanges,
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save'),
        ),
      ],
    );
  }

  void _deleteDevice() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final success = await ref
          .read(trainingDeviceControllerProvider.notifier)
          .deleteDevice(widget.device.id);

      if (mounted) {
        if (success) {
          Navigator.of(context).pop(); // Close edit dialog
          widget.onUpdate();
          _showSuccessSnackBar('Device deleted successfully');
        } else {
          final error = ref.read(trainingDeviceControllerProvider).error;
          _showErrorSnackBar(error ?? 'Failed to delete device');
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Failed to delete device: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _saveChanges() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showErrorSnackBar('Device name cannot be empty');
      return;
    }

    // Check if anything actually changed
    final hasChanges = name != widget.device.nickname ||
        _currentSize != widget.device.sizeMm ||
        _selectedColor != widget.device.color;

    if (!hasChanges) {
      Navigator.of(context).pop();
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final success = await ref
          .read(trainingDeviceControllerProvider.notifier)
          .updateDevice(
            device: widget.device,
            nickname: name != widget.device.nickname ? name : null,
            sizeMm: _currentSize != widget.device.sizeMm ? _currentSize : null,
            color: _selectedColor != widget.device.color ? _selectedColor : null,
          );

      if (mounted) {
        if (success) {
          Navigator.of(context).pop();
          widget.onUpdate();
          _showSuccessSnackBar('Device updated successfully');
        } else {
          final error = ref.read(trainingDeviceControllerProvider).error;
          _showErrorSnackBar(error ?? 'Failed to update device');
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Failed to update device: ${e.toString()}');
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