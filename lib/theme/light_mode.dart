import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

ThemeData lightMode = ThemeData(
  textTheme: GoogleFonts.nunitoTextTheme().apply(bodyColor: const Color(0xFF1B5E20)),
  colorScheme: const ColorScheme.light(
    surface: Color(0xFFF8FFF8),
    primary: Color.fromARGB(255, 46, 125, 50),
    secondary: Color(0xFF66BB6A),
    tertiary: Color(0xFF4CAF50),
    inversePrimary: Color(0xFF1B5E20),
    onSurface: Color(0xFF1B5E20),
    onPrimary: Colors.white,
    outline: Color(0xFF81C784),
  ),
  scaffoldBackgroundColor: const Color(0xFFF8FFF8),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFF2E7D32),
    foregroundColor: Colors.white,
    elevation: 0,
    titleTextStyle: TextStyle(
      color: Colors.white,
      fontSize: 20,
      fontWeight: FontWeight.w600,
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    prefixIconColor: const Color(0xFF4CAF50),
    hintStyle: const TextStyle(color: Color(0xFF81C784)),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFF4CAF50), width: 2),
    ),
  ),
  cardTheme: const CardThemeData(
    color: Colors.white,
    elevation: 2,
    shadowColor: Color(0x1A000000),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF2E7D32),
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
);