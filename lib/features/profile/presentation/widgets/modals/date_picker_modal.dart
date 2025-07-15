import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'dart:ui';
import 'package:gradient_borders/gradient_borders.dart';

class DatePickerModal extends StatefulWidget {
  final DateTime? initialDate;
  final Function(DateTime) onDateChanged;
  
  const DatePickerModal({
    super.key,
    this.initialDate,
    required this.onDateChanged,
  });

  @override
  State<DatePickerModal> createState() => _DatePickerModalState();
}

class _DatePickerModalState extends State<DatePickerModal> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    
    // Set default date if none provided (25 years old)
    _selectedDate = widget.initialDate ?? DateTime.now().subtract(const Duration(days: 365 * 25));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return ClipRRect(
      borderRadius: BorderRadius.circular(25),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
        child: Container(
          height: 373,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFF443e3b).withValues(alpha: 0.5),
                const Color(0xFF282b32).withValues(alpha: 0.5),
              ],
            ),
            borderRadius: BorderRadius.circular(25),
            border: GradientBoxBorder(
              gradient: LinearGradient(
                colors: [
                  colorScheme.primary,
                  colorScheme.secondaryContainer,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              width: 2,
            ),
          ),
          child: Column(
            children: [
              // Header with title
              Container(
                height: 60,
                padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
                child: Text(
                  'Select your birthdate',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
              // Date picker
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: _selectedDate,
                  maximumDate: DateTime.now().subtract(const Duration(days: 365 * 13)),
                  minimumDate: DateTime.now().subtract(const Duration(days: 365 * 120)),
                  onDateTimeChanged: (date) {
                    setState(() {
                      _selectedDate = date;
                    });
                    widget.onDateChanged(date);
                  },
                ),
              ),
              // Continue button
              Container(
                height: 60,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      'continue',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Shows the date picker modal
}