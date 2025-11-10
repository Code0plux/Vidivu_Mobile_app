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
  String role = 'student';

  void register() async {
    final String firstName = firstNameController.text.trim();
    final String lastName = lastNameController.text.trim();
    final String email = emailController.text.trim();
    final String password = passwordController.text.trim();
    final String confirmPassword = confirmPasswordController.text.trim();

    if (firstName.isEmpty || password.isEmpty || lastName.isEmpty || email.isEmpty || confirmPassword.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter all the fields")),
      );
      setState(() => isLoading = false);
      return;
}
    setState(() => isLoading = true);
    try {
      final user = await _authService.registerUser(
        firstName: firstNameController.text,
        lastName: lastNameController.text,
        email: emailController.text,
        password: passwordController.text,
        role: role,
      );
     
      print("Registered user: ${user?.email}");
           Navigator.push(context,
                        MaterialPageRoute(
                        builder: (context) =>
                        HomePage(),
                          ),
                        );
    } catch (e) {
      print("Registration error: $e");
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

                          SizedBox(height: screenHeight * 0.005),

                          TextFieldWidget(
                              controller: firstNameController,
                              hintText: "First Name",
                              isObscureText: false),

                          SizedBox(height: screenHeight * 0.025),

                          TextFieldWidget(
                              controller: lastNameController,
                              hintText: "Last Name",
                              isObscureText: false),

                          SizedBox(height: screenHeight * 0.025),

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

                          SizedBox(height: screenHeight * 0.005),

                          DropdownButton<String>(
                          value: role,
                          items: const [
                          DropdownMenuItem(value: 'student', child: Text('Student')),
                          DropdownMenuItem(value: 'senior', child: Text('Senior')),
                          ],
                          onChanged: (value) => setState(() => role = value!),
                    ),

                          SizedBox(height: screenHeight * 0.015),
                          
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