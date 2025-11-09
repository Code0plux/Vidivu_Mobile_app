import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

ThemeData darkMode = ThemeData(
  textTheme:
      GoogleFonts.nunitoTextTheme().apply(bodyColor: const Color(0xff030229)),
    colorScheme: const ColorScheme.light(
      surface: Color.fromARGB(255, 9, 9, 9),
      primary: Color.fromARGB(255, 20, 20, 20),
      secondary: Color.fromARGB(255, 29, 29, 29),
      tertiary: Color.fromARGB(255, 105, 105, 105),
      inversePrimary: Color.fromARGB(255, 195, 195, 195),
    ),
    scaffoldBackgroundColor: const Color.fromARGB(255, 9, 9, 9));
