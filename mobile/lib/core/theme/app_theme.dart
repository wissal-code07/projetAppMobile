import 'package:flutter/material.dart';

/// Couleurs et styles communs. Responsable : M2.
class AppTheme {
  static const Color primary = Color(0xFF2E7D32);

  static ThemeData get light => ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: primary),
        useMaterial3: true,
      );
}
