import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

ThemeData lightMode = ThemeData(
  textTheme:
      GoogleFonts.nunitoTextTheme().apply(bodyColor: const Color(0xff030229)),
    colorScheme: ColorScheme.light(
      surface: Color.fromARGB(223, 105, 224, 49),
      primary: Colors.grey.shade500,
      secondary: Colors.grey.shade200,
      tertiary: Colors.grey.shade700,
      inversePrimary: Colors.grey.shade700,
    ),
    scaffoldBackgroundColor: const Color.fromARGB(255, 183, 243, 155)
    );