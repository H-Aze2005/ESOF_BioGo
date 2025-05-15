import 'package:biogo/main.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'signUpPage.dart';
import 'tags.dart';
import 'utils.dart';
import 'forgotPassword.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  Color userInput = Colors.transparent;
  Color passwordInput = Colors.transparent;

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
                              style: TextStyle(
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
                              style: TextStyle(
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
                TextField(
                  controller: _usernameController,
                  decoration: InputDecoration(
                    labelText: 'Username',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide(color: userInput, width: 2.0),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide(
                        color:
                            userInput, // Border color when the field is not focused
                        width: 2.0,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20.0),
                      borderSide: BorderSide(
                        color:
                            userInput, // Border color when the field is focused
                        width: 2.0,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide(color: userInput, width: 2.0),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide(
                        color:
                            userInput, // Border color when the field is not focused
                        width: 2.0,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20.0),
                      borderSide: BorderSide(
                        color:
                            userInput, // Border color when the field is focused
                        width: 2.0,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 0),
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
                        child: const Text(
                          'Esqueceu-se da Password?',
                          style: TextStyle(color: Colors.blue),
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
                Hero(
                  tag: Tags.logButton,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF307BDD), // Blue
                          Color(0xFF5FBF00), // Green
                        ],
                      ),
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    child: ElevatedButton(
                      onPressed: () async {
                        try {
                          // Get the username from the TextField
                          final username = _usernameController.text.trim();
                          final password =
                              _passwordController.text
                                  .trim(); // Replace with a password TextField if needed

                          if (username.isEmpty || password.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Por favor preenche o nome de utilizador e a palavra-passe.',
                                ),
                              ),
                            );
                            return;
                          }

                          // Query Firestore to find the email associated with the username
                          final querySnapshot =
                              await FirebaseFirestore.instance
                                  .collection('users')
                                  .where('username', isEqualTo: username)
                                  .get();

                          if (querySnapshot.docs.isNotEmpty) {
                            // Get the user document
                            final userDoc = querySnapshot.docs.first;

                            // Extract the uid from the document
                            final uid = userDoc.data()['uid'];
                            final email = userDoc.data()['email'] ?? '';

                            // Debug: Print the fetched uid
                            print('UID found for username $username: $uid');
                            print('Email found for username $username: $email');

                            if (email.isEmpty) {
                              throw FirebaseAuthException(
                                code: 'missing-email',
                                message:
                                    'O email não foi encontrado na base de dados.',
                              );
                            }

                            // Authenticate the user with Firebase Authentication
                            UserCredential userCredential = await FirebaseAuth
                                .instance
                                .signInWithEmailAndPassword(
                                  email: email,
                                  password: password,
                                );

                            setState(() {
                              userInput =
                                  Colors.transparent; // Update border color
                              passwordInput = Colors.transparent;
                            });

                            // Navigate to the Home screen
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => MainScreen(),
                              ),
                            );
                          } else {
                            // No user found with the provided username
                            setState(() {
                              userInput = Colors.red; // Update border color
                            });
                            Utils.printError(
                              context,
                              'No user found for the username: $username',
                            );
                          }
                        } on FirebaseAuthException catch (e) {
                          if (e.code == 'user-not-found') {
                            print('No user found for that email.');
                          } else if (e.code == 'wrong-password') {
                            print('Wrong password provided for that user.');
                            setState(() {
                              passwordInput = Colors.red; // Update border color
                            });
                          } else {
                            print('Erro: ${e.message}');
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                      ),
                      child: const Text(
                        'Login',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
