import 'package:flutter/material.dart';

class DateOfBirthWidget extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final ValueChanged<DateTime> onDateChanged;
  final DateTime? initialValue;

  const DateOfBirthWidget({
    super.key,
    required this.formKey,
    required this.onDateChanged,
    this.initialValue,
  });

  @override
  State<DateOfBirthWidget> createState() => _DateOfBirthWidgetState();
}

class _DateOfBirthWidgetState extends State<DateOfBirthWidget> {
  final _dobController = TextEditingController();
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    if (widget.initialValue != null) {
      _selectedDate = widget.initialValue;
      _dobController.text = _formatDate(widget.initialValue!);
    }
  }

  @override
  void dispose() {
    _dobController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: TextFormField(
        controller: _dobController,
        readOnly: true,
        decoration: InputDecoration(
          labelText: 'Date of Birth',
          hintText: 'Select your date of birth',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          prefixIcon: const Icon(Icons.calendar_today_outlined),
          suffixIcon: IconButton(
            icon: const Icon(Icons.edit_calendar),
            onPressed: () => _selectDate(context),
          ),
        ),
        validator: (value) {
          if (_selectedDate == null) {
            return 'Please select your date of birth';
          }
          
          final age = _calculateAge(_selectedDate!);
          if (age < 13) {
            return 'You must be at least 13 years old';
          }
          if (age > 120) {
            return 'Please enter a valid date of birth';
          }
          
          return null;
        },
        onTap: () => _selectDate(context),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final now = DateTime.now();
    final initialDate = _selectedDate ?? DateTime(now.year - 25, now.month, now.day);
    
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - 120),
      lastDate: DateTime(now.year - 13),
      helpText: 'Select your date of birth',
      cancelText: 'Cancel',
      confirmText: 'Select',
    );

    if (pickedDate != null && pickedDate != _selectedDate) {
      setState(() {
        _selectedDate = pickedDate;
        _dobController.text = _formatDate(pickedDate);
      });
      widget.onDateChanged(pickedDate);
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  int _calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month || 
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }
}