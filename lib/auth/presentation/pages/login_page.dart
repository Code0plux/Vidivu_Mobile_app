// ignore_for_file: use_build_context_synchronously

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:vidivu_app/auth/data/auth_service.dart';
import 'package:vidivu_app/auth/presentation/pages/register_page.dart';
import 'package:vidivu_app/components/button_widget.dart';
import 'package:vidivu_app/components/text_field_widget.dart';
import 'package:vidivu_app/core/presentation/pages/home_page.dart';
import 'package:vidivu_app/core/presentation/pages/senior_dashboard.dart';

import '../../../constant/api_url.dart';

class LoginPage extends StatefulWidget {
  final Function()? togglePages;

  const LoginPage({super.key, required this.togglePages});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final AuthService _authService = AuthService();

  bool isLoading = false;
  String? emailError;
  String? passwordError;
  String? generalError;

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  String _getErrorMessage(String error) {
    // Decode HTML entities
    String decodedError = error.replaceAll('&quot;', '"').replaceAll('&amp;', '&');
    
    if (decodedError.toLowerCase().contains('invalid credentials')) {
      return 'Invalid credentials';
    } else if (decodedError.toLowerCase().contains('401') || 
               decodedError.toLowerCase().contains('unauthorized')) {
      return 'Invalid credentials';
    } else if (decodedError.toLowerCase().contains('400') || 
               decodedError.toLowerCase().contains('bad request')) {
      return 'Invalid input. Please check your details';
    } else if (decodedError.toLowerCase().contains('500')) {
      return 'Server error. Please try again later';
    } else if (decodedError.toLowerCase().contains('network') || 
               decodedError.toLowerCase().contains('connection')) {
      return 'Network error. Check your connection';
    }
    return 'Login failed. Please try again';
  }

  void login() async {
    FocusScope.of(context).unfocus();
    
    setState(() {
      emailError = null;
      passwordError = null;
      generalError = null;
    });

    final String email = emailController.text.trim();
    final String password = passwordController.text.trim();

    // Validation
    if (email.isEmpty) {
      setState(() => emailError = "Email cannot be empty");
      return;
    }

    if (!_isValidEmail(email)) {
      setState(() => emailError = "Please enter a valid email address");
      return;
    }

    if (password.isEmpty) {
      setState(() => passwordError = "Password cannot be empty");
      return;
    }

    if (password.length < 6) {
      setState(() => passwordError = "Password must be at least 6 characters");
      return;
    }

    setState(() => isLoading = true);

    try {
      final user = await _authService.loginUser(email, password);

      if (user != null) {
        if (user.role == 'senior') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const SeniorDashboard()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomePage()),
          );
        }
      }
    } catch (e) {
      setState(() => generalError = _getErrorMessage(e.toString()));
      Timer(const Duration(seconds: 3), () {
        if (mounted) setState(() => generalError = null);
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
  return Scaffold(
  resizeToAvoidBottomInset: false, // <-- prevent full relayout
  body: SafeArea(
    child: AnimatedPadding(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              Text(
                "VIDIVU",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.inversePrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Welcome Back! Log In To Your Account.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  color: Theme.of(context).colorScheme.inversePrimary,
                ),
              ),
              const SizedBox(height: 36),
              TextFieldWidget(
                controller: emailController,
                hintText: "E - Mail",
                isObscureText: false,
              ),
              if (emailError != null)
                Container(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.only(top: 4, left: 12),
                  child: Text(
                    emailError!,
                    style: TextStyle(color: Colors.red.shade600, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 20),
              TextFieldWidget(
                controller: passwordController,
                hintText: "Password",
                isObscureText: true,
              ),
              if (passwordError != null)
                Container(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.only(top: 4, left: 12),
                  child: Text(
                    passwordError!,
                    style: TextStyle(color: Colors.red.shade600, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 36),
              ButtonWidget(onTap: login, text: "Login", isLoading: isLoading),
              if (generalError != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(top: 16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    border: Border.all(color: Colors.red.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    generalError!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.red.shade700, fontSize: 14),
                  ),
                ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Don't have an Account?",
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.inversePrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => RegisterPage(
                            togglePages: widget.togglePages,
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      "Create one!",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.lightBlue,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  ),
);

  }
}
