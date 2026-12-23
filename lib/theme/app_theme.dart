import 'package:flutter/material.dart';

class AppTheme {
  // Paleta oficial de traeme.ar
  static const Color dark = Color(0xFF102C25); // Verde oscuro principal
  static const Color green = Color(0xFF19A875); // Verde esmeralda
  static const Color lime = Color(0xFFC8F36A); // Verde lima de acento
  static const Color light = Color(0xFFF6F8F4); // Fondo claro suave
  static const Color gray = Color(0xFF68756F); // Textos secundarios
  static const Color highlightBg = Color(0xFFEAF3E9); // Fondo suave destacado
  static const Color border = Color(0xFFE9EEE8); // Bordes sutiles de tarjetas

  // Alias unificados para que Cadete, Comercio y Admin hereden la paleta oficial
  static const Color primaryColor = green;
  static const Color secondaryColor = dark;
  static const Color backgroundColor = light;
  static const Color successColor = green;

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: dark,
        primary: dark,
        secondary: green,
        tertiary: lime,
        surface: light,
      ),
      scaffoldBackgroundColor: light,
      appBarTheme: const AppBarTheme(
        backgroundColor: dark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 19,
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: border),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: lime.withValues(alpha: 0.45),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: dark,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            );
          }
          return const TextStyle(
            color: gray,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: dark);
          }
          return const IconThemeData(color: gray);
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: lime,
          foregroundColor: dark,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}