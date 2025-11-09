import 'package:flutter/material.dart';
import 'package:vidivu_app/auth/presentation/pages/login_page.dart';

import '../../../components/button_widget.dart';
import '../../../components/text_field_widget.dart';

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

  void register() {
    final String email = emailController.text;
    final String password = passwordController.text;
    final String confirmPassword = confirmPasswordController.text;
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

    return Scaffold(body: SafeArea(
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
                              "Welcome! Create Your Account.",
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

                          SizedBox(height: screenHeight * 0.025),

                          TextFieldWidget(
                              controller: confirmPasswordController,
                              hintText: "Confirm Password",
                              isObscureText: true),

                          SizedBox(height: screenHeight * 0.045),
                          
                          ButtonWidget(onTap: register, text: "Register"),

                          SizedBox(height: screenHeight * 0.025),
                  
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(
                    top: screenHeight * 0.005, bottom: screenHeight * 0.015),
                                child: Text(
                  textAlign: TextAlign.center,
                  "Have an Account?",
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
                          builder: (context) => LoginPage(togglePages: widget.togglePages)));
                                },
                                child: Padding(
                  padding: EdgeInsets.only(
                      top: screenHeight * 0.005, bottom: screenHeight * 0.015),
                  child: const Text(
                    textAlign: TextAlign.center,
                    "Login!",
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