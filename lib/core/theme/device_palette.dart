import 'package:flutter/material.dart';

/// Colours a user can give a training device, in picker order (4 per row).
abstract final class DevicePalette {
  /// Colour selected when a new device is created.
  static const Color initial = Color(0xFFE53E3E);

  static const List<Color> colors = [
    // Reds
    Color(0xFFFF6B6B), Color(0xFFE53E3E), Color(0xFFDC2626), Color(0xFF991B1B),
    Color(0xFFFC8181), Color(0xFFFF4757), Color(0xFFFF3838), Color(0xFFE74C3C),
    // Oranges
    Color(0xFFFF9F43), Color(0xFFDD6B20), Color(0xFFEA580C), Color(0xFFC2410C),
    Color(0xFFFFB347), Color(0xFFFF8C42), Color(0xFFFF7849), Color(0xFFD97706),
    // Yellows
    Color(0xFFFFD93D), Color(0xFFD69E2E), Color(0xFFEAB308), Color(0xFFA16207),
    Color(0xFFFFE066), Color(0xFFFFCC02), Color(0xFFFACC15), Color(0xFFCA8A04),
    // Greens
    Color(0xFF6BCF7F), Color(0xFF38A169), Color(0xFF059669), Color(0xFF047857),
    Color(0xFF68D391), Color(0xFF48BB78), Color(0xFF22C55E), Color(0xFF16A34A),
    // Teals
    Color(0xFF4ECDC4), Color(0xFF319795), Color(0xFF0D9488), Color(0xFF0F766E),
    Color(0xFF81E6D9), Color(0xFF4FD1C7), Color(0xFF14B8A6), Color(0xFF0891B2),
    // Blues
    Color(0xFF74B9FF), Color(0xFF3182CE), Color(0xFF2563EB), Color(0xFF1D4ED8),
    Color(0xFF63B3ED), Color(0xFF4299E1), Color(0xFF3B82F6), Color(0xFF1E40AF),
    // Purples
    Color(0xFFA29BFE), Color(0xFF805AD5), Color(0xFF7C3AED), Color(0xFF5B21B6),
    Color(0xFF9F7AEA), Color(0xFF8B5CF6), Color(0xFF7C2D12), Color(0xFF6D28D9),
    // Pinks
    Color(0xFFFF7675), Color(0xFFD53F8C), Color(0xFFEC4899), Color(0xFFBE185D),
    Color(0xFFFBB6CE), Color(0xFFF472B6), Color(0xFFE879F9), Color(0xFFC026D3),
    // Grays
    Color(0xFF8395A7), Color(0xFF57606F), Color(0xFF2F3542), Color(0xFF1E293B),
    Color(0xFFA0AEC0), Color(0xFF718096), Color(0xFF4A5568), Color(0xFF2D3748),
    // Browns
    Color(0xFFD2B48C), Color(0xFF8B4513), Color(0xFF92400E), Color(0xFF78350F),
    Color(0xFFDEB887), Color(0xFFCD853F), Color(0xFFA0522D), Color(0xFF744210),
  ];
}
