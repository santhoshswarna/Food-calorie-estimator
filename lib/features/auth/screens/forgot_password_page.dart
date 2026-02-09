import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailController = TextEditingController();
  String _message = '';
  bool _isLoading = false;

  Future<void> _sendPasswordResetEmail() async {
    setState(() {
      _isLoading = true;
      _message = '';
    });

    try {
      if (_emailController.text.trim().isEmpty) {
        throw FirebaseAuthException(code: 'empty-email', message: 'Please enter your email address.');
      }
      
      // CRITICAL: Sends the password reset link to the provided email
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: _emailController.text.trim(),
      );

      _message = 'Password reset link sent! Check your email (and spam folder).';
      _emailController.clear();

    } on FirebaseAuthException catch (e) {
      // Handle common errors like user not found
      if (e.code == 'user-not-found') {
        _message = 'No user found with that email.';
      } else if (e.code == 'invalid-email') {
        _message = 'The email address is not valid.';
      } else {
        _message = 'Error: ${e.message}';
      }
    } catch (e) {
      _message = e.toString();
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Forgot Password'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white, // White text for dark background
      ),
      extendBodyBehindAppBar: true,

      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              image: const DecorationImage(
                image: AssetImage('assets/images/backgroundimage.png'), 
                fit: BoxFit.cover,
                opacity: 0.25, 
              ),
              gradient: LinearGradient(
                colors: [
                  Colors.black87, 
                  Colors.black45, 
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // 2. FOREGROUND LAYER (The Form Content)
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Enter your email to receive a password reset link.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, color: Colors.white70),
                  ),
                  const SizedBox(height: 30),

                  // Email Input Field
                  TextField(
                    controller: _emailController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Email Address',
                      labelStyle: const TextStyle(color: Colors.white70),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.1),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.cyan)),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  
                  const SizedBox(height: 30),

                  // Submit Button or Loading Indicator
                  _isLoading
                      ? const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.cyan))
                      : ElevatedButton(
                          onPressed: _sendPasswordResetEmail,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            backgroundColor: Colors.cyan,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text('Send Reset Link', style: TextStyle(fontSize: 18, color: Colors.black)),
                        ),
                  
                  const SizedBox(height: 20),

                  // Message Display
                  if (_message.isNotEmpty)
                    Text(
                      _message,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: _message.contains('Error') || _message.contains('No user') ? Colors.redAccent : Colors.greenAccent,
                      ),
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