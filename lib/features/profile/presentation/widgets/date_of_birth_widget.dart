import 'package:flutter/material.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/config/defaults.dart';
import '../../domain/services/age_calculator.dart';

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
          labelText: AppStrings.dateOfBirth,
          hintText: AppStrings.selectDateOfBirth,
          border: const OutlineInputBorder(
            borderRadius: AppBorderRadii.md,
          ),
          prefixIcon: const Icon(Icons.calendar_today_outlined),
          suffixIcon: IconButton(
            icon: const Icon(Icons.edit_calendar),
            onPressed: () => _selectDate(context),
          ),
        ),
        validator: (value) {
          if (_selectedDate == null) {
            return AppStrings.dateOfBirthRequired;
          }

          return AgeCalculator.getAgeValidationError(_selectedDate!);
        },
        onTap: () => _selectDate(context),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final now = DateTime.now();
    final initialDate = _selectedDate ??
        DateTime(now.year - AppDefaults.defaultAgeYears, now.month, now.day);

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - AppDefaults.maxAgeYears),
      lastDate: DateTime(now.year - AppDefaults.minAgeYears),
      helpText: AppStrings.selectDateOfBirth,
      cancelText: AppStrings.cancel,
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
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
