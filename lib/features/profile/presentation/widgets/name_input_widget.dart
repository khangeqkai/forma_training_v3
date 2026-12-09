import 'package:flutter/material.dart';
import '../../../../core/utils/form_validators.dart';
import '../../../../core/theme/app_theme.dart';
import '../profile_strings.dart';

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
          labelText: ProfileStrings.fullName,
          hintText: ProfileStrings.enterYourFullName,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppBorderRadius.sm),
          ),
          prefixIcon: const Icon(Icons.person_outline),
        ),
        validator: FormValidators.validateName,
        onChanged: (value) {
          widget.onNameChanged(value);
        },
      ),
    );
  }
}