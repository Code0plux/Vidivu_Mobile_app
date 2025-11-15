import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

ThemeData neonMode = ThemeData(
  textTheme:
      GoogleFonts.righteousTextTheme().apply(bodyColor: const Color(0xff030229)),
    colorScheme: ColorScheme.light(
      surface: Color(0xFF7D3AC1),
      primary: Color(0xFFBB86FC),
      secondary: Color(0xFF00FFF0),
      tertiary: Color(0xFFFF00E4),
      inversePrimary: Color(0xFFF5F5F5),
    ),
    scaffoldBackgroundColor: Color(0xFF2B0066),
    );