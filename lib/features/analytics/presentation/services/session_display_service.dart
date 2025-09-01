import 'package:flutter/material.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../../../train/domain/entities/session_rating_entity.dart';

class SessionDisplayService {
  String formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day.toString().padLeft(2, '0')}, ${date.year}';
  }

  String buildDeviceDisplayText(MaxPullSessionEntity session) {
    String displayText = session.deviceName ?? '';
    
    // Add size if available
    if (session.deviceSizeMm != null) {
      displayText += ', ${session.deviceSizeMm!.toStringAsFixed(0)}mm';
    }
    
    return displayText;
  }

  Color parseDeviceColor(String colorHex, Color fallbackColor) {
    try {
      String hex = colorHex.replaceAll('#', ''); // Remove # if present
      if (hex.length == 6) {
        hex = 'FF$hex'; // Add alpha if missing (fully opaque)
      } else if (hex.length != 8) {
        // Invalid hex, return fallback color
        return fallbackColor;
      }
      return Color(int.parse(hex, radix: 16));
    } catch (e) {
      // Fall back to fallback color if parsing fails
      return fallbackColor;
    }
  }

  String getSessionRatingDisplayName(String ratingValue) {
    // Convert string value back to SessionRating object and get display name
    try {
      final rating = SessionRating.allRatings.firstWhere(
        (rating) => rating.value == ratingValue,
      );
      return rating.displayName;
    } catch (e) {
      // Fallback to the raw value if conversion fails
      return ratingValue;
    }
  }

  String buildRatingAndNotesText(MaxPullSessionEntity session) {
    final hasRating = session.sessionRating.isNotEmpty;
    final hasNotes = session.notes?.isNotEmpty == true;
    
    if (hasRating && hasNotes) {
      // Both rating and notes: "Very Hard John poke me today"
      return '${getSessionRatingDisplayName(session.sessionRating)}  ${session.notes!}';
    } else if (hasRating) {
      // Only rating: "Very Hard"
      return getSessionRatingDisplayName(session.sessionRating);
    } else if (hasNotes) {
      // Only notes: "John poke me today"
      return session.notes!;
    } else {
      // Should not happen due to the if condition, but just in case
      return '';
    }
  }
}