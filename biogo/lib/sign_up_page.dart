import 'package:biogo/widgets/custom_input.dart';
import 'package:biogo/widgets/submit_button.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:biogo/main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_page.dart';
import 'tags.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  SignUpPageState createState() => SignUpPageState();
}

class SignUpPageState extends State<SignUpPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? emailError;
  String? usernameError;
  String? passwordError;
  String? confirmPasswordError;

  void _signUp() async {
    final email = _emailController.text.trim();
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    setState(() {
      emailError = null;
      usernameError = null;
      passwordError = null;
      confirmPasswordError = null;
    });

    // Empty check
    if (email.isEmpty) {
      setState(() {
        emailError = 'Email cannot be empty.';
      });
      return;
    }
    if (username.isEmpty) {
      setState(() {
        usernameError = 'Username cannot be empty.';
      });
      return;
    }
  
    // Password check
    if (password.isEmpty) {
      setState(() {
        passwordError = 'Password cannot be empty.';
      });
      return;
    }
    if (confirmPassword.isEmpty) {
      setState(() {
        confirmPasswordError = 'Password confirmation cannot be empty.';
      });
      return;
    }
    if (password != confirmPassword) {
      setState(() {
        confirmPasswordError = 'Password confirmation must match.';
      });
      return;
    }

    // Email check
    final emailQuery =
        await FirebaseFirestore.instance
            .collection('users')
            .where('email', isEqualTo: email)
            .get();

    if (emailQuery.docs.isNotEmpty) {
      setState(() {
        emailError = 'This email is already registered.';
      });
      return;
    }

    // Username check
    final usernameQuery =
        await FirebaseFirestore.instance
            .collection('users')
            .where('username', isEqualTo: username)
            .get();
    if (usernameQuery.docs.isNotEmpty) {
      setState(() {
        usernameError = 'This username is already taken.';
      });
      return;
    }

    // All good
    setState(() {
      emailError = null;
      usernameError = null;
      passwordError = null;
      confirmPasswordError = null;
    });

    try {
      // Create user in Firebase Authentication
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      // Get the UID of the created user
      String uid = userCredential.user!.uid;

      // Create a Firestore entry for the user
      await _firestore.collection('users').doc(uid).set({
        'uid': uid, // Add the UID field
        'username': username,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
        'points': 0,
        'weeklyPoints': 0,
        'darkMode': false,
      });

      // Navigate to the main screen
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MainScreen()),
      );
    } on FirebaseAuthException catch(e) {
      setState(() {
        switch (e.code) {
          case 'invalid-email':
            emailError = 'Please enter a valid email address.';
            break;
          case 'email-already-in-use':
            emailError = 'This email is already registered.';
            break;
          case 'weak-password':
            passwordError = 'The password is too weak (minimum 6 characters).';
            break;
          default:
            emailError = 'An unexpected error occurred: ${e.message}';
        }
      });      
    } catch (e) {
      setState(() {
        emailError = 'An unexpected error occurred.';
      });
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
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => LoginPage(),
                                ),
                              );
                            },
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
                            onPressed: () {},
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
                            color: Colors.transparent,
                          ),
                          Container(
                            width: MediaQuery.of(context).size.width * 0.4,
                            height: 4,
                            color: Colors.black,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                CustomInput(
                  controller: _emailController,
                  label: "Email",
                  errorText: emailError,
                ),
                const SizedBox(height: 16),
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
                const SizedBox(height: 16),
                CustomInput(
                  controller: _confirmPasswordController,
                  label: "Confirm Password",
                  obscureText: true,
                  errorText: confirmPasswordError,
                ),
                const SizedBox(height: 16),
                SubmitButton(
                  label: "Sign Up",
                  onPressed: _signUp,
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
