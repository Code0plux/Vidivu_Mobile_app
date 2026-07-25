import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart';
import 'auth/presentation/pages/auth_page.dart';
import 'theme/theme_cubit.dart';
import 'splash_screen.dart';

void main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized(); 
  
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  
  runApp(
    MultiProvider(
      providers: [
        BlocProvider(create: (context) => ThemeCubit()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeData>(
      builder: (context, currentTheme) {
        return AnimatedTheme(
          data: currentTheme,
          duration: const Duration(milliseconds: 200),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: currentTheme,
            home: const SplashScreen(),
            routes: {
              '/login': (context) => const AuthPage(),
            },
          ),
        );
      }
    );
  }
}