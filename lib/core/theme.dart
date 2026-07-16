import 'package:flutter/material.dart';

/// Tema institucional (azul 0xFF1A237E, Material 3, claro y oscuro).
/// Tipografía por defecto de Flutter (empaquetada): sin descargas en runtime.
abstract final class AppTheme {
  static const Color _semilla = Color(0xFF1A237E);

  static ThemeData claro() => _base(Brightness.light);
  static ThemeData oscuro() => _base(Brightness.dark);

  static ThemeData _base(Brightness brillo) {
    final esquema = ColorScheme.fromSeed(seedColor: _semilla, brightness: brillo);
    return ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        isDense: true,
      ),
      cardTheme: const CardThemeData(
        elevation: 1,
        margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
