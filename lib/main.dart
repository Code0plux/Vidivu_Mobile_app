import 'package:flutter/material.dart';
import 'core/presentation/pages/home_page.dart';
import 'theme/light_mode.dart';

import 'auth/presentation/pages/auth_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: lightMode,
      home: const HomePage(),
    );
  }
}
                       

