import 'package:flutter/material.dart';

/// Cores e estilos padronizados do app (claro e escuro).
class TemaMangeFlix {
  static const Color corPrincipal = Color(0xFF7C3AED);
  static const Color corNota = Color(0xFFF5B301);

  static ThemeData claro() => _tema(Brightness.light);
  static ThemeData escuro() => _tema(Brightness.dark);

  static ThemeData _tema(Brightness brilho) {
    final cores = ColorScheme.fromSeed(seedColor: corPrincipal, brightness: brilho);
    return ThemeData(
      colorScheme: cores,
      useMaterial3: true,
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        filled: true,
        fillColor: cores.surfaceContainerHighest.withValues(alpha: 0.4),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      cardTheme: CardThemeData(
        clipBehavior: Clip.antiAlias,
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
