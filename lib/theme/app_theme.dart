import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E88E5)),
      scaffoldBackgroundColor: Colors.transparent,
      fontFamily: 'Roboto',
    );
  }

  /// Frosted-glass style card used across the app.
  static BoxDecoration glassCard({double radius = 24}) {
    return BoxDecoration(
      color: Colors.white.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
    );
  }
}
