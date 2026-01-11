import 'dart:async';
import 'package:flutter/material.dart';
import 'package:vidivu_app/auth/presentation/pages/login_page.dart';

import '../../../components/button_widget.dart';
import '../../../components/text_field_widget.dart';
import '../../../core/presentation/pages/home_page.dart';
import '../../data/auth_service.dart';

class RegisterPage extends StatefulWidget {

  final Function()? togglePages;

  const RegisterPage({super.key, required this.togglePages});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();

  final _authService = AuthService();
  bool isLoading = false;
  static const String role = 'student'; // Fixed as student
  
  String? firstNameError;
  String? lastNameError;
  String? emailError;
  String? passwordError;
  String? confirmPasswordError;
  String? generalError;

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  String _getErrorMessage(String error) {
    // Decode HTML entities
    String decodedError = error.replaceAll('&quot;', '"').replaceAll('&amp;', '&');
    
    if (decodedError.toLowerCase().contains('email already exists') ||
        decodedError.toLowerCase().contains('already registered') ||
        decodedError.toLowerCase().contains('user already exists') ||
        decodedError.toLowerCase().contains('409')) {
      return 'Email already registered. Please use a different email';
    } else if (decodedError.toLowerCase().contains('400') || 
               decodedError.toLowerCase().contains('bad request')) {
      return 'Invalid input. Please check your details';
    } else if (decodedError.toLowerCase().contains('500')) {
      return 'Server error. Please try again later';
    } else if (decodedError.toLowerCase().contains('network') || 
               decodedError.toLowerCase().contains('connection')) {
      return 'Network error. Check your connection';
    }
    return 'Registration failed. Please try again';
  }

  void register() async {
    FocusScope.of(context).unfocus();
    
    setState(() {
      firstNameError = null;
      lastNameError = null;
      emailError = null;
      passwordError = null;
      confirmPasswordError = null;
      generalError = null;
    });

    final String firstName = firstNameController.text.trim();
    final String lastName = lastNameController.text.trim();
    final String email = emailController.text.trim();
    final String password = passwordController.text.trim();
    final String confirmPassword = confirmPasswordController.text.trim();

    // Validation
    if (firstName.isEmpty) {
      setState(() => firstNameError = "First name is required");
      return;
    }

    if (lastName.isEmpty) {
      setState(() => lastNameError = "Last name is required");
      return;
    }

    if (email.isEmpty) {
      setState(() => emailError = "Email is required");
      return;
    }

    if (!_isValidEmail(email)) {
      setState(() => emailError = "Please enter a valid email address");
      return;
    }

    if (password.isEmpty) {
      setState(() => passwordError = "Password is required");
      return;
    }

    if (password.length < 6) {
      setState(() => passwordError = "Password must be at least 6 characters");
      return;
    }

    if (confirmPassword.isEmpty) {
      setState(() => confirmPasswordError = "Please confirm your password");
      return;
    }

    if (password != confirmPassword) {
      setState(() => confirmPasswordError = "Passwords do not match");
      return;
    }
    
    setState(() => isLoading = true);
    try {
      final user = await _authService.registerUser(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        role: role,
      );
     
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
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
  resizeToAvoidBottomInset: false,
  body: SafeArea(
    child: Padding(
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
                "Welcome! Create Your Account.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  color: Theme.of(context).colorScheme.inversePrimary,
                ),
              ),
              const SizedBox(height: 36),
              TextFieldWidget(
                controller: firstNameController,
                hintText: "First Name",
                isObscureText: false,
              ),
              if (firstNameError != null)
                Container(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.only(top: 4, left: 12),
                  child: Text(
                    firstNameError!,
                    style: TextStyle(color: Colors.red.shade600, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 20),
              TextFieldWidget(
                controller: lastNameController,
                hintText: "Last Name",
                isObscureText: false,
              ),
              if (lastNameError != null)
                Container(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.only(top: 4, left: 12),
                  child: Text(
                    lastNameError!,
                    style: TextStyle(color: Colors.red.shade600, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 20),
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
              const SizedBox(height: 20),
              TextFieldWidget(
                controller: confirmPasswordController,
                hintText: "Confirm Password",
                isObscureText: true,
              ),
              if (confirmPasswordError != null)
                Container(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.only(top: 4, left: 12),
                  child: Text(
                    confirmPasswordError!,
                    style: TextStyle(color: Colors.red.shade600, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 20),
              ButtonWidget(onTap: register, text: "Register", isLoading: isLoading),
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
                    "Have an Account?",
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
                          builder: (context) => LoginPage(
                            togglePages: widget.togglePages,
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      "Login!",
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