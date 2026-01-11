import 'package:flutter/material.dart';
import 'package:vidivu_app/auth/data/token_service.dart';
import 'package:vidivu_app/auth/presentation/pages/auth_page.dart';
import 'package:vidivu_app/core/presentation/pages/home_page.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: TokenService.isLoggedIn(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        if (snapshot.data == true) {
          return const HomePage();
        } else {
          return const AuthPage();
        }
      },
    );
  }
}