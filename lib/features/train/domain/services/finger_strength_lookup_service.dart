import 'dart:convert';
import 'package:flutter/services.dart';

class FingerStrengthData {
  final String grade;
  final String scale;
  final double oneHandedPercentage;
  
  const FingerStrengthData({
    required this.grade,
    required this.scale,
    required this.oneHandedPercentage,
  });
}

class FingerStrengthLookupService {
  static Map<String, Map<String, double>>? _boulderingCache;
  static Map<String, Map<String, double>>? _sportClimbingCache;
  
  /// Loads bouldering finger strength data from CSV
  Future<Map<String, Map<String, double>>> loadBoulderingStrengthData() async {
    if (_boulderingCache != null) return _boulderingCache!;
    
    try {
      final csvData = await rootBundle.loadString('docs/bouldering_finger_strength_ratios.csv');
      final lines = const LineSplitter().convert(csvData);
      
      final Map<String, Map<String, double>> strengthByScale = {
        'V-scale': {},
        'Fontainebleau (Font)': {},
      };
      
      // Skip header
      for (var i = 1; i < lines.length; i++) {
        final values = lines[i].split(',');
        if (values.length >= 8) {
          final vGrade = values[1].trim();
          final fontGrade = values[2].trim();
          final realisticBenchmark = double.tryParse(values[6].trim()) ?? 0; // New realistic benchmark column
          
          strengthByScale['V-scale']![vGrade] = realisticBenchmark;
          strengthByScale['Fontainebleau (Font)']![fontGrade] = realisticBenchmark;
        }
      }
      
      _boulderingCache = strengthByScale;
      return strengthByScale;
    } catch (e) {
      // Error loading bouldering strength data: $e
      return {};
    }
  }
  
  /// Loads sport climbing finger strength data from CSV
  Future<Map<String, Map<String, double>>> loadSportClimbingStrengthData() async {
    if (_sportClimbingCache != null) return _sportClimbingCache!;
    
    try {
      final csvData = await rootBundle.loadString('docs/sport_climbing_finger_strength_ratios.csv');
      final lines = const LineSplitter().convert(csvData);
      
      final Map<String, Map<String, double>> strengthByScale = {
        'YDS (USA)': {},
        'French (Sport)': {},
        'Ewbank (AUS/NZ)': {},
      };
      
      // Skip header
      for (var i = 1; i < lines.length; i++) {
        final values = lines[i].split(',');
        if (values.length >= 9) {
          final ydsGrade = values[1].trim();
          final frenchGrade = values[2].trim();
          final ewbankGrade = values[3].trim();
          final realisticBenchmark = double.tryParse(values[7].trim()) ?? 0; // New realistic benchmark column
          
          strengthByScale['YDS (USA)']![ydsGrade] = realisticBenchmark;
          strengthByScale['French (Sport)']![frenchGrade] = realisticBenchmark;
          strengthByScale['Ewbank (AUS/NZ)']![ewbankGrade] = realisticBenchmark;
        }
      }
      
      _sportClimbingCache = strengthByScale;
      return strengthByScale;
    } catch (e) {
      // Error loading sport climbing strength data: $e
      return {};
    }
  }
  
  /// Gets finger strength percentage for a specific bouldering grade
  /// If "I don't know" is selected, returns the lowest grade strength (VB = 20%)
  Future<double?> getBoulderingStrengthPercentage(String? scale, String? grade) async {
    if (scale == null || grade == null) return null;
    
    // For "I don't know", use lowest bouldering grade strength (VB = 20%)
    if (scale == "I don't know" || grade == "I don't know") {
      return 20.0; // VB grade strength percentage
    }
    
    final data = await loadBoulderingStrengthData();
    return data[scale]?[grade];
  }
  
  /// Gets finger strength percentage for a specific sport climbing grade
  /// If "I don't know" is selected, returns the lowest grade strength (5.6 = 35%)
  Future<double?> getSportClimbingStrengthPercentage(String? scale, String? grade) async {
    if (scale == null || grade == null) return null;
    
    // For "I don't know", use lowest sport climbing grade strength (5.6 = 35%)
    if (scale == "I don't know" || grade == "I don't know") {
      return 35.0; // 5.6 grade strength percentage
    }
    
    final data = await loadSportClimbingStrengthData();
    return data[scale]?[grade];
  }
  
  /// Calculates the optimal endurance target based on climbing grades
  /// Returns percentage of body weight that should be used as manual target
  Future<double?> calculateOptimalEnduranceTarget({
    required String? boulderingScale,
    required String? boulderingGrade,
    required String? sportClimbingScale,
    required String? sportClimbingGrade,
  }) async {
    // Get strength percentages for both disciplines
    final boulderingStrength = await getBoulderingStrengthPercentage(
      boulderingScale,
      boulderingGrade,
    );
    
    final sportClimbingStrength = await getSportClimbingStrengthPercentage(
      sportClimbingScale,
      sportClimbingGrade,
    );
    
    // Return the higher of the two percentages, or null if both are unavailable
    if (boulderingStrength != null && sportClimbingStrength != null) {
      return boulderingStrength > sportClimbingStrength 
          ? boulderingStrength 
          : sportClimbingStrength;
    } else if (boulderingStrength != null) {
      return boulderingStrength;
    } else if (sportClimbingStrength != null) {
      return sportClimbingStrength;
    }
    
    return null;
  }
}