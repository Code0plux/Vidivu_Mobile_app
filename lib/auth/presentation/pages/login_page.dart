import 'package:flutter/material.dart';
import 'package:vidivu_app/auth/presentation/pages/register_page.dart';
import 'package:vidivu_app/components/button_widget.dart';
import 'package:vidivu_app/components/text_field_widget.dart';

class LoginPage extends StatefulWidget {

  final Function()? togglePages;

  const LoginPage({super.key, required this.togglePages});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  void login() {
    final String email = emailController.text;
    final String password = passwordController.text;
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
                          builder: (context) => RegisterPage(togglePages: widget.togglePages,)));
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
