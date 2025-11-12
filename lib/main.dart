import 'package:flutter/material.dart';
import 'package:vidivu_app/core/presentation/pages/home_page.dart';
import 'theme/light_mode.dart';

import 'auth/presentation/pages/auth_page.dart';
import 'theme/neon_mode.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: neonMode,
      home: const HomePage(),
    );
  }
}
                       

