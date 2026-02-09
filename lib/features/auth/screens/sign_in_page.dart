import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'forgot_password_page.dart';
import 'sign_up_page.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _errorMessage = '';

  Future<void> _signIn() async {
    try {
      // NOTE: You have two 'Sign In' buttons in your original code. 
      // This function handles the actual login logic.
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
    } on FirebaseAuthException catch (e) {
      setState(() {
        if (e.code == 'user-not-found') {
          _errorMessage = 'No user found for that email.';
        } else if (e.code == 'wrong-password') {
          _errorMessage = 'Wrong password provided for that user.';
        } else {
          _errorMessage = 'An unknown error occurred.';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // The Scaffold is used with a transparent AppBar to let the background shine through
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign In'),
        backgroundColor: Colors.transparent, // Make AppBar area transparent
        elevation: 0, // Remove AppBar shadow
        foregroundColor: Colors.white, // Ensure text/icons are visible on dark background
      ),
      extendBodyBehindAppBar: true, // Allows the body content to extend under the AppBar

      // CORE CHANGE: Use Stack for Layering
      body: Stack(
        children: [
          // 1. BACKGROUND LAYER (Image + Gradient Overlay)
          Container(
            decoration: BoxDecoration(
              // Background Image and Opacity
              image: const DecorationImage(
                image: AssetImage('assets/images/backgroundimage.png'), // <--- REPLACE WITH YOUR IMAGE PATH
                fit: BoxFit.cover,
                opacity: 0.25, // Image opacity (25%)
              ),
              // Gradient Overlay (Dark Blue/Black Fade)
              gradient: LinearGradient(
                colors: [
                  Colors.black87, // Dark near the top
                  Colors.black45, // Slightly lighter near the bottom
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // 2. FOREGROUND LAYER (The Login Form Content)
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32.0), // Increased padding for better look
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Welcome Back",
                    style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white), // White text for visibility
                  ),
                  const SizedBox(height: 40),

                  // Email Field
                  TextField(
                    controller: _emailController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Email',
                      labelStyle: const TextStyle(color: Colors.white70),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.1),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 15),

                  // Password Field
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Password',
                      labelStyle: const TextStyle(color: Colors.white70),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.1),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                    ),
                  ),

                  // Error Message
                  if (_errorMessage.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        _errorMessage,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    ),
                  
                  // Forgot Password? Button
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const ForgotPasswordPage()),
                        );
                      },
                      child: const Text('Forgot Password?', style: TextStyle(color: Colors.cyanAccent)),
                    ),
                  ),

                  const SizedBox(height: 10),
                  
                  // Primary Login Button (Used the first 'Sign In' function)
                  ElevatedButton(
                    onPressed: _signIn,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Colors.cyan,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Log In', style: TextStyle(fontSize: 18, color: Colors.black)),
                  ),
                  
                  const SizedBox(height: 20),

                  // Sign Up Link
                  TextButton(
                    onPressed: () {
                      // NOTE: Assuming SignUpPage is accessible here
                      // You had two duplicate 'Sign In' buttons and one 'Log In' button. I removed the duplicate 'Sign In's.
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SignUpPage()), 
                      );
                    },
                    child: const Text('Don\'t have an account? Sign Up', style: TextStyle(color: Colors.white70)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}