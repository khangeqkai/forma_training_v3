import 'package:flutter/material.dart';

/// Available training profile icons
class TrainingIcons {
  static const Map<String, IconData> icons = {
    // Training & Exercise Icons
    'timer': Icons.timer,
    'fitness_center': Icons.fitness_center,
    'speed': Icons.speed,
    'flash_on': Icons.flash_on,
    'whatshot': Icons.whatshot,
    'trending_up': Icons.trending_up,
    'sports': Icons.sports,
    'directions_run': Icons.directions_run,
    'sports_gymnastics': Icons.sports_gymnastics,
    'sports_martial_arts': Icons.sports_martial_arts,
    'self_improvement': Icons.self_improvement,
    'track_changes': Icons.track_changes,
    'play_arrow': Icons.play_arrow,
    'pause': Icons.pause,
    'stop': Icons.stop,
    'repeat': Icons.repeat,
    'shuffle': Icons.shuffle,
    'skip_next': Icons.skip_next,
    'fast_forward': Icons.fast_forward,
    'slow_motion_video': Icons.slow_motion_video,
    
    // Strength & Power Icons
    'security': Icons.security,
    'battery_full': Icons.battery_full,
    'power': Icons.power,
    'bolt': Icons.bolt,
    'emergency': Icons.emergency,
    'rocket_launch': Icons.rocket_launch,
    'electric_bolt': Icons.electric_bolt,
    'energy_savings_leaf': Icons.energy_savings_leaf,
    'power_settings_new': Icons.power_settings_new,
    'battery_charging_full': Icons.battery_charging_full,
    'offline_bolt': Icons.offline_bolt,
    'thunderstorm': Icons.thunderstorm,
    'flash_auto': Icons.flash_auto,
    'zap': Icons.electric_bolt,
    
    // Target & Achievement Icons
    'my_location': Icons.my_location,
    'gps_fixed': Icons.gps_fixed,
    'star': Icons.star,
    'workspace_premium': Icons.workspace_premium,
    'emoji_events': Icons.emoji_events,
    'military_tech': Icons.military_tech,
    'stars': Icons.stars,
    'star_border': Icons.star_border,
    'star_half': Icons.star_half,
    'grade': Icons.grade,
    'verified': Icons.verified,
    'medal': Icons.military_tech,
    'trophy': Icons.emoji_events,
    'award_star': Icons.workspace_premium,
    'celebration': Icons.celebration,
    'local_fire_department': Icons.local_fire_department,
    
    // Mountain & Climbing Icons
    'terrain': Icons.terrain,
    'landscape': Icons.landscape,
    'hiking': Icons.hiking,
    'nights_stay': Icons.nights_stay,
    'wb_sunny': Icons.wb_sunny,
    'ac_unit': Icons.ac_unit,
    'mountain_flag': Icons.flag,
    'explore': Icons.explore,
    'compass': Icons.explore,
    'nature': Icons.nature,
    'nature_people': Icons.nature_people,
    'outdoor_grill': Icons.outdoor_grill,
    'camping': Icons.cabin,
    'backpack': Icons.backpack,
    'map': Icons.map,
    'place': Icons.place,
    'location_on': Icons.location_on,
    'peak': Icons.terrain,
    'rock': Icons.landscape,
    
    // Focus & Precision Icons
    'center_focus_strong': Icons.center_focus_strong,
    'adjust': Icons.adjust,
    'filter_center_focus': Icons.filter_center_focus,
    'radio_button_checked': Icons.radio_button_checked,
    'lens': Icons.lens,
    'visibility': Icons.visibility,
    'remove_red_eye': Icons.remove_red_eye,
    'search': Icons.search,
    'zoom_in': Icons.zoom_in,
    'zoom_out': Icons.zoom_out,
    'center_focus_weak': Icons.center_focus_weak,
    'crosshairs': Icons.gps_fixed,
    'target': Icons.my_location,
    'bullseye': Icons.adjust,
    
    // Endurance & Duration Icons
    'hourglass_empty': Icons.hourglass_empty,
    'hourglass_full': Icons.hourglass_full,
    'access_time': Icons.access_time,
    'schedule': Icons.schedule,
    'update': Icons.update,
    'loop': Icons.loop,
    'autorenew': Icons.autorenew,
    'refresh': Icons.refresh,
    'rotate_right': Icons.rotate_right,
    'sync': Icons.sync,
    'cached': Icons.cached,
    'history': Icons.history,
    'restore': Icons.restore,
    'timelapse': Icons.timelapse,
    'alarm': Icons.alarm,
    'alarm_on': Icons.alarm_on,
    'watch_later': Icons.watch_later,
    'more_time': Icons.more_time,
    'pending': Icons.pending,
    
    // Heart & Cardio Icons
    'favorite': Icons.favorite,
    'monitor_heart': Icons.monitor_heart,
    'local_hospital': Icons.local_hospital,
    'healing': Icons.healing,
    'favorite_border': Icons.favorite_border,
    'health_and_safety': Icons.health_and_safety,
    'medical_services': Icons.medical_services,
    'pulse': Icons.monitor_heart,
    'heartbeat': Icons.favorite,
    
    // Nature & Elements Icons
    'water_drop': Icons.water_drop,
    'air': Icons.air,
    'park': Icons.park,
    'forest': Icons.forest,
    'eco': Icons.eco,
    'grass': Icons.grass,
    'local_florist': Icons.local_florist,
    'wb_cloudy': Icons.wb_cloudy,
    'cloud': Icons.cloud,
    'waves': Icons.waves,
    'water': Icons.water,
    'opacity': Icons.opacity,
    'filter_vintage': Icons.filter_vintage,
    'filter_b_and_w': Icons.filter_b_and_w,
    
    // Geometric & Abstract Icons
    'circle': Icons.circle,
    'square': Icons.square,
    'change_history': Icons.change_history,
    'hexagon': Icons.hexagon,
    'diamond': Icons.diamond,
    'grain': Icons.grain,
    'crop_square': Icons.crop_square,
    'rectangle': Icons.crop_landscape,
    'triangle': Icons.change_history,
    'pentagon': Icons.pentagon,
    'star_outline': Icons.star_border,
    'plus': Icons.add,
    'minus': Icons.remove,
    'multiply': Icons.close,
    'divide': Icons.horizontal_rule,
    'equals': Icons.drag_handle,
    'infinity': Icons.all_inclusive,
    'percent': Icons.percent,
    
    // Numbers & Metrics Icons  
    'numbers': Icons.numbers,
    'tag': Icons.tag,
    'label': Icons.label,
    'bookmark': Icons.bookmark,
    'flag': Icons.flag,
    'push_pin': Icons.push_pin,
    'room': Icons.room,
    'location_pin': Icons.location_on,
    
    // Tools & Equipment Icons
    'build': Icons.build,
    'construction': Icons.construction,
    'handyman': Icons.handyman,
    'engineering': Icons.engineering,
    'precision_manufacturing': Icons.precision_manufacturing,
    'settings': Icons.settings,
    'tune': Icons.tune,
    'build_circle': Icons.build_circle,
    'hardware': Icons.hardware,
  };

  /// Default icon for new profiles
  static const String defaultIconName = 'timer';
  
  /// Get IconData by name, returns null if iconName is null/empty
  static IconData? getIcon(String? iconName) {
    if (iconName == null || iconName.isEmpty) {
      return null;
    }
    return icons[iconName] ?? icons[defaultIconName]!;
  }
  
  /// Get IconData by name with fallback, never returns null
  static IconData getIconWithFallback(String? iconName) {
    if (iconName == null || iconName.isEmpty) {
      return icons[defaultIconName]!;
    }
    return icons[iconName] ?? icons[defaultIconName]!;
  }
  
  /// Get all available icon names sorted alphabetically
  static List<String> get availableIconNames {
    final names = icons.keys.toList();
    names.sort();
    return names;
  }
  
  /// Get icons organized by category for selection UI
  static Map<String, List<String>> get categorizedIcons {
    return {
      'Climbing & Movement': [
        'terrain', 'landscape', 'hiking', 'trending_up', 'sports_gymnastics', 
        'self_improvement', 'directions_run', 'backpack', 'explore', 'ac_unit'
      ],
      'Strength & Power': [
        'fitness_center', 'bolt', 'flash_on', 'whatshot', 'rocket_launch', 
        'emergency', 'battery_full', 'power', 'electric_bolt', 'security'
      ],
      'Focus & Targets': [
        'center_focus_strong', 'my_location', 'gps_fixed', 'track_changes', 
        'adjust', 'visibility', 'lens', 'search'
      ],
      'Time & Endurance': [
        'timer', 'access_time', 'schedule', 'hourglass_empty', 'alarm', 
        'loop', 'refresh', 'timelapse', 'more_time'
      ],
      'Performance & Goals': [
        'trending_up', 'star', 'emoji_events', 'military_tech', 'workspace_premium',
        'verified', 'grade', 'celebration'
      ],
      'Training Controls': [
        'play_arrow', 'pause', 'stop', 'speed', 'slow_motion_video', 'sports'
      ],
      'Body & Health': [
        'favorite', 'monitor_heart', 'healing', 'health_and_safety'
      ],
      'Abstract & Symbols': [
        'circle', 'hexagon', 'diamond', 'star_outline', 'change_history', 'grain'
      ],
    };
  }
  
  /// Get display name for an icon (convert snake_case to readable format)
  static String getDisplayName(String iconName) {
    return iconName.split('_').map((word) => 
      '${word[0].toUpperCase()}${word.substring(1)}'
    ).join(' ');
  }
}