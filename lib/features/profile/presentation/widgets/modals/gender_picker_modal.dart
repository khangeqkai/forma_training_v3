import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'dart:ui';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../domain/entities/user_profile_entity.dart';

class GenderPickerModal extends StatefulWidget {
  final Gender? initialGender;
  final Function(Gender) onGenderChanged;
  
  const GenderPickerModal({
    super.key,
    this.initialGender,
    required this.onGenderChanged,
  });

  @override
  State<GenderPickerModal> createState() => _GenderPickerModalState();
}

class _GenderPickerModalState extends State<GenderPickerModal> {
  late FixedExtentScrollController _scrollController;
  late Gender _selectedGender;

  @override
  void initState() {
    super.initState();
    
    // Set default gender if none provided
    _selectedGender = widget.initialGender ?? const Gender.male();
    
    // Set scroll controller to correct initial position
    final genders = [
      const Gender.male(),
      const Gender.female(),
      const Gender.other(),
    ];
    
    int initialIndex = 0;
    for (int i = 0; i < genders.length; i++) {
      if (genders[i].runtimeType == _selectedGender.runtimeType) {
        initialIndex = i;
        break;
      }
    }
    
    _scrollController = FixedExtentScrollController(initialItem: initialIndex);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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
                  'Select your gender',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
              // Gender picker
              Expanded(
                child: CupertinoPicker(
                  scrollController: _scrollController,
                  itemExtent: 44,
                  onSelectedItemChanged: (index) {
                    final genders = [
                      const Gender.male(),
                      const Gender.female(),
                      const Gender.other(),
                    ];
                    setState(() {
                      _selectedGender = genders[index];
                    });
                    widget.onGenderChanged(genders[index]);
                  },
                  children: const [
                    Center(child: Text('Male', style: TextStyle(color: Colors.white))),
                    Center(child: Text('Female', style: TextStyle(color: Colors.white))),
                    Center(child: Text('Other', style: TextStyle(color: Colors.white))),
                  ],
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

  /// Shows the gender picker modal
}