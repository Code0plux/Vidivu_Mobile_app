import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vidivu_app/core/presentation/pages/home_page.dart';
import 'theme/light_mode.dart';

import 'auth/presentation/pages/auth_page.dart';
import 'theme/neon_mode.dart';
import 'theme/theme_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(BlocProvider(create: (context) => ThemeCubit(), child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeData>(
      builder: (context, currentTheme) {
        return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: currentTheme,
        home: const HomePage(),
      );
    }
    );
  }
}
                       

