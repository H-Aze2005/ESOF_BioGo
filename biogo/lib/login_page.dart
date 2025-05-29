import 'package:biogo/main.dart';
import 'package:biogo/widgets/custom_input.dart';
import 'package:biogo/widgets/submit_button.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'sign_up_page.dart';
import 'tags.dart';
import 'forgot_password.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  LoginPageState createState() => LoginPageState();
}

class LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? usernameError;
  String? passwordError;

  void _logIn() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    // Reset errors
    setState(() {
      usernameError = null;
      passwordError = null;
    });

    // Empty check
    if (username.isEmpty) {
      setState(() {
        usernameError = 'Username cannot be empty.';
      });
      return;
    }

    if (password.isEmpty) {
      setState(() {
        passwordError = 'Password cannot be empty.';
      });
      return;
    }

    try {
      // Find the email associated with the username
      final querySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('username', isEqualTo: username)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        setState(() {
          usernameError = 'Invalid username or password.';
          passwordError = 'Invalid username or password.';
        });
        return;
      }

      // Get the user document
      final userData = querySnapshot.docs.first.data();
      final email = userData['email'] ?? '';

      if (email.isEmpty) {
        setState(() => usernameError = 'Email not found for this username.');
        return;
      }

      // Try logging in with email and password
      await _auth.signInWithEmailAndPassword(email: email, password: password);

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => MainScreen()),
      );

    } on FirebaseAuthException catch (e) {
      setState(() {
        switch (e.code) {
          case 'user-not-found':
            usernameError = 'Invalid username or password.';
            passwordError = 'Invalid username or password.';
            break;
          case 'wrong-password':
            usernameError = 'Invalid username or password.';
            passwordError = 'Invalid username or password.';
            break;
          case 'invalid-email':
            usernameError = 'Invalid email in account.';
            break;
          default:
            usernameError = 'Invalid username or password.';
            passwordError = 'Invalid username or password.';
        }
      });
    } catch (e) {
      setState(() => usernameError = 'Something went wrong. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(color: Colors.white),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Image.asset('public/blob.png'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Hero(
                  tag: Tags.logo,
                  child: Image.asset(
                    'public/BioGoLogo.png',
                    width: 200,
                    height: 200,
                  ),
                ),
                const SizedBox(height: 32),
                Hero(
                  tag: Tags.logSign,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          TextButton(
                            onPressed: () {},
                            child: Text(
                              'Log In',
                              style: GoogleFonts.montserrat(
                                fontSize: 24,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SignUpPage(),
                                ),
                              );
                            },
                            child: Text(
                              'Sign Up',
                              style: GoogleFonts.montserrat(
                                fontSize: 24,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Container(
                            width: MediaQuery.of(context).size.width * 0.4,
                            height: 4,
                            color: Colors.black,
                          ),
                          Container(
                            width: MediaQuery.of(context).size.width * 0.4,
                            height: 4,
                            color: Colors.transparent,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                CustomInput(
                  controller: _usernameController,
                  label: "Username",
                  errorText: usernameError,
                ),
                const SizedBox(height: 16),
                CustomInput(
                  controller: _passwordController,
                  label: "Password",
                  obscureText: true,
                  errorText: passwordError,
                ),
                Row(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ForgotPasswordPage(),
                            ),
                          );
                        },
                        child: Text(
                          'Esqueceu-se da Password?',
                          style: GoogleFonts.montserrat(color: Colors.blue),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ForgotPasswordPage(),
                          ),
                        );
                      },
                      child: Image.asset('public/arrow-up-right.png'),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                SubmitButton(
                  label: "Log In",
                  onPressed: _logIn,
                  tag: Tags.logButton
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
