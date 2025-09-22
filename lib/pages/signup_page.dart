// ignore_for_file: use_key_in_widget_constructors, library_private_types_in_public_api, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:notes/pages/home_page.dart';
import '../auth_service.dart';

class SignupPage extends StatefulWidget { 
  @override
  _SignupPageState createState() => _SignupPageState(); 
}

class _SignupPageState extends State<SignupPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final auth = AuthService();
  bool _loading = false;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100], 
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400), 
          child: Card(
            elevation: 6,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min, 
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    "Sign Up",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal, 
                    ),
                  ),
                  const SizedBox(height: 20),

                  
                  TextField(
                    controller: emailController,
                    decoration: InputDecoration(
                      labelText: "Email",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),

                  
                  TextField(
                    controller: passwordController,
                    decoration: InputDecoration(
                      labelText: "Password",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    obscureText: true,
                  ),
                  const SizedBox(height: 20),

                  
                  _loading
                      ? const Center(child: CircularProgressIndicator())
                      : ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal, 
                            foregroundColor: Colors.white,
                            padding:
                                const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            setState(() => _loading = true);
                            try {
                              final response = await auth.signUp(
                                emailController.text.trim(),
                                passwordController.text.trim(),
                              );

                              if (response.session != null) {
                                _showMessage("Signup successful! Logged in.");
                                 Navigator.pushReplacement(
                                       context,
                                        MaterialPageRoute(builder: (_) => HomePage()),
                                        );
                              } else {
                                final loginResponse = await auth.signIn(
                                  emailController.text.trim(),
                                  passwordController.text.trim(),
                                );

                                if (loginResponse.session != null) {
                                  _showMessage(
                                      "Signup + auto login successful!");
                                  Navigator.pop(context);
                                } else {
                                  _showMessage(
                                    "Signup worked, but confirmation required.",
                                  );
                                }
                              }
                            } catch (e) {
                              _showMessage("Error: $e");
                            } finally {
                              setState(() => _loading = false);
                            }
                          },
                          child: const Text(
                            "Sign Up",
                            style: TextStyle(fontSize: 16),
                          ),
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
