import 'package:flutter/material.dart';

class AppTheme {
  // Paleta oficial de la web trae.me
  static const Color dark = Color(0xFF102C25);        // Verde oscuro profundo
  static const Color green = Color(0xFF19A875);       // Verde esmeralda principal
  static const Color lime = Color(0xFFC8F36A);        // Verde lima acento (.me)
  static const Color light = Color(0xFFF6F8F4);       // Fondo claro suave
  static const Color gray = Color(0xFF5C6B66);        // Texto secundario
  static const Color border = Color(0xFFE2E8E4);      // Bordes sutiles
  static const Color highlightBg = Color(0xFFEEF7E4); // Fondo suave lima

  // Alias para que todas las pantallas nuevas tomen la paleta oficial automáticamente
  static const Color primaryColor = green;
  static const Color secondaryColor = dark;
  static const Color successColor = green;
  static const Color backgroundColor = light;

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: green,
        primary: green,
        secondary: dark,
        surface: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: dark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: green,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: dark,
          side: const BorderSide(color: border, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: lime.withValues(alpha: 0.45),
      ),
    );
  }
}