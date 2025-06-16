import 'package:flutter/material.dart';

class NameInputWidget extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final ValueChanged<String> onNameChanged;
  final String? initialValue;

  const NameInputWidget({
    super.key,
    required this.formKey,
    required this.onNameChanged,
    this.initialValue,
  });

  @override
  State<NameInputWidget> createState() => _NameInputWidgetState();
}

class _NameInputWidgetState extends State<NameInputWidget> {
  final _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialValue != null) {
      _nameController.text = widget.initialValue!;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: TextFormField(
        controller: _nameController,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: 'Full Name',
          hintText: 'Enter your full name',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          prefixIcon: const Icon(Icons.person_outline),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter your name';
          }
          if (value.trim().length < 2) {
            return 'Name must be at least 2 characters';
          }
          if (value.trim().length > 50) {
            return 'Name must be less than 50 characters';
          }
          // Check for basic name validation (letters, spaces, hyphens)
          final nameRegex = RegExp(r'^[a-zA-Z\s\-\.]+$');
          if (!nameRegex.hasMatch(value.trim())) {
            return 'Please enter a valid name';
          }
          return null;
        },
        onChanged: (value) {
          widget.onNameChanged(value);
        },
      ),
    );
  }
}