// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:vidivu_app/auth/data/auth_service.dart';
import 'package:vidivu_app/auth/presentation/pages/register_page.dart';
import 'package:vidivu_app/components/button_widget.dart';
import 'package:vidivu_app/components/text_field_widget.dart';
import 'package:vidivu_app/core/presentation/pages/home_page.dart';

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

  void login() async  {
    final String email = emailController.text.trim();
    final String password = passwordController.text.trim();

    setState(() => isLoading = true);

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Email and password cannot be empty")),
      );
      setState(() => isLoading = false);
      return;
    }
  Text("🌐 Sending request to ${api_url.baseUrl}/api/auth/login", style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.inversePrimary));

    try {
      Text("➡️ Logging in with $email", style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.inversePrimary));
      final user = await _authService.loginUser(email, password);

      if (user != null) {
        Text("✅ Logged in as: ${user.email}", style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.inversePrimary));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Welcome ${user.firstName}!")),
        );
           Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                HomePage(),
                          ),
                        );
      } else {
        Text("No user returned from login.", style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.inversePrimary));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Login failed, please try again.")),
        );
      }
    } catch (e) {
      Text("Login error: $e", style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.inversePrimary));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e",style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.inversePrimary))),
      );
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
    var screenSize = MediaQuery.of(context).size;

    var screenWidth = screenSize.width;
    var screenHeight = screenSize.height;

    return Scaffold(
        body: SafeArea(
            child: Center(
                child: SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(
                top: screenHeight * 0.05, bottom: screenHeight * 0.015),
            child: Text(
              "VIDIVU",
              style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.inversePrimary),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
                top: screenHeight * 0.005, bottom: screenHeight * 0.015),
            child: Text(
              textAlign: TextAlign.center,
              "Welcome Back! Log In To Your Account.",
              style: TextStyle(
                  fontSize: 20,
                  color: Theme.of(context).colorScheme.inversePrimary),
            ),
          ),
          SizedBox(height: screenHeight * 0.045),
          TextFieldWidget(
              controller: emailController,
              hintText: "E - Mail",
              isObscureText: false),
          SizedBox(height: screenHeight * 0.025),
          TextFieldWidget(
              controller: passwordController,
              hintText: "Password",
              isObscureText: true),
          SizedBox(height: screenHeight * 0.045),
          ButtonWidget(onTap: login, text: "Login"),
          SizedBox(height: screenHeight * 0.025),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.only(
                    top: screenHeight * 0.005, bottom: screenHeight * 0.015),
                child: Text(
                  textAlign: TextAlign.center,
                  "Don't have an Account?",
                  style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.inversePrimary),
                ),
              ),
              SizedBox(width: screenWidth * 0.025),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => RegisterPage(
                                togglePages: widget.togglePages,
                              )));
                },
                child: Padding(
                  padding: EdgeInsets.only(
                      top: screenHeight * 0.005, bottom: screenHeight * 0.015),
                  child: const Text(
                    textAlign: TextAlign.center,
                    "Create one!",
                    style: TextStyle(fontSize: 14, color: Colors.lightBlue),
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    ))));
  }
}
