import 'dart:convert';
import 'package:flutter/services.dart';
import '../../../../core/services/logger_service.dart';
import '../../domain/entities/climbing_grade_entity.dart';

/// Data source for loading climbing grade data from CSV files
/// Handles the infrastructure concerns of accessing bundled assets
abstract class ClimbingGradeDataSource {
  Future<Map<ClimbingType, Map<String, List<String>>>> loadClimbingGrades();
}

class ClimbingGradeDataSourceImpl implements ClimbingGradeDataSource {
  static Map<ClimbingType, Map<String, List<String>>>? _cachedGrades;

  @override
  Future<Map<ClimbingType, Map<String, List<String>>>> loadClimbingGrades() async {
    if (_cachedGrades != null) {
      LoggerService.logAction(
        action: 'load_climbing_grades',
        feature: 'profile',
        result: 'cache_hit',
        context: {'grades_count': _cachedGrades!.length},
      );
      return _cachedGrades!;
    }

    final stopwatch = LoggerService.startPerformanceTracking('load_climbing_grades', feature: 'profile');
    
    LoggerService.logAction(
      action: 'load_climbing_grades',
      feature: 'profile',
      result: 'initiated',
      context: {'source': 'csv_files'},
    );

    try {
      // Load bouldering grades
      final boulderingData = await rootBundle.loadString('bouldering_grades_scales.csv');
      final boulderingGrades = _parseBoulderingGrades(boulderingData);

      // Load sport climbing grades  
      final sportClimbingData = await rootBundle.loadString('sport_climbing_grades_scales.csv');
      final sportClimbingGrades = _parseSportClimbingGrades(sportClimbingData);

      _cachedGrades = {
        const ClimbingType.bouldering(): boulderingGrades,
        const ClimbingType.sportClimbing(): sportClimbingGrades,
      };

      LoggerService.logAction(
        action: 'load_climbing_grades',
        feature: 'profile',
        result: 'success',
        context: {
          'bouldering_scales': boulderingGrades.length,
          'sport_climbing_scales': sportClimbingGrades.length,
          'total_types': _cachedGrades!.length,
          'performance_ms': stopwatch.elapsedMilliseconds,
        },
      );
      
      return _cachedGrades!;
    } catch (e) {
      LoggerService.logError(
        action: 'load_climbing_grades',
        feature: 'profile',
        errorMessage: 'Failed to load CSV files',
        error: e,
        context: {'performance_ms': stopwatch.elapsedMilliseconds},
      );
      
      // Return default structure with "I don't know" options
      final defaultGrades = {
        const ClimbingType.bouldering(): {
          "I don't know": ["I don't know"],
        },
        const ClimbingType.sportClimbing(): {
          "I don't know": ["I don't know"],
        },
      };
      
      LoggerService.logAction(
        action: 'load_climbing_grades',
        feature: 'profile',
        result: 'fallback_to_default',
        context: {'performance_ms': stopwatch.elapsedMilliseconds},
      );
      
      return defaultGrades;
    }
  }

  Map<String, List<String>> _parseBoulderingGrades(String csvData) {
    final lines = const LineSplitter().convert(csvData);
    final Map<String, List<String>> gradesByScale = {};
    
    // Parse header to get scale names
    if (lines.isEmpty) return {};
    
    final headers = lines[0].split(',');
    for (var header in headers) {
      gradesByScale[header.trim()] = [];
    }
    
    // Parse grades
    for (var i = 1; i < lines.length; i++) {
      final values = lines[i].split(',');
      for (var j = 0; j < values.length && j < headers.length; j++) {
        final grade = values[j].trim();
        if (grade.isNotEmpty) {
          gradesByScale[headers[j].trim()]?.add(grade);
        }
      }
    }
    
    return gradesByScale;
  }

  Map<String, List<String>> _parseSportClimbingGrades(String csvData) {
    final lines = const LineSplitter().convert(csvData);
    final Map<String, List<String>> gradesByScale = {};
    
    // Parse header to get scale names
    if (lines.isEmpty) return {};
    
    final headers = lines[0].split(',');
    for (var header in headers) {
      gradesByScale[header.trim()] = [];
    }
    
    // Parse grades
    for (var i = 1; i < lines.length; i++) {
      final values = lines[i].split(',');
      for (var j = 0; j < values.length && j < headers.length; j++) {
        final grade = values[j].trim();
        if (grade.isNotEmpty) {
          gradesByScale[headers[j].trim()]?.add(grade);
        }
      }
    }
    
    return gradesByScale;
  }
}