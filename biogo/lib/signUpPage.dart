import 'package:flutter/material.dart';
import 'package:biogo/main.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'loginPage.dart';
import 'tags.dart';
import 'utils.dart';

class SignUpPage extends StatefulWidget {
  @override
  _SignUpPageState createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _userNameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _passwordConfirmController =
      TextEditingController();

  Color emailInputColor = Colors.transparent;
  Color usernameInputColor = Colors.transparent;
  Color passwordInputColor = Colors.transparent;
  Color passwordConfirmInputColor = Colors.transparent;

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
                              style: TextStyle(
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
                TextField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide(
                        color: emailInputColor,
                        width: 2.0,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20.0),
                      borderSide: BorderSide(
                        color: emailInputColor,
                        width: 2.0,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _userNameController,
                  decoration: InputDecoration(
                    labelText: 'Username',
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide(
                        color: usernameInputColor,
                        width: 2.0,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20.0),
                      borderSide: BorderSide(
                        color: usernameInputColor,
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
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide(
                        color: passwordInputColor,
                        width: 2.0,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20.0),
                      borderSide: BorderSide(
                        color: passwordInputColor,
                        width: 2.0,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordConfirmController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Confirm Password',
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide(
                        color: passwordConfirmInputColor,
                        width: 2.0,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20.0),
                      borderSide: BorderSide(
                        color: passwordConfirmInputColor,
                        width: 2.0,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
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
                        final email = _emailController.text.trim();
                        final username = _userNameController.text.trim();
                        final password = _passwordController.text.trim();
                        final password2 =
                            _passwordConfirmController.text.trim();

                        setState(() {
                          passwordInputColor = Colors.transparent;
                          emailInputColor = Colors.transparent;
                          usernameInputColor = Colors.transparent;
                          passwordConfirmInputColor = Colors.transparent;
                        });
                        if (email.isEmpty) {
                          setState(() {
                            emailInputColor = Colors.red;
                          });
                          Utils.printError(context, 'Email is empty!');
                          return;
                        }
                        if (username.isEmpty) {
                          setState(() {
                            usernameInputColor = Colors.red;
                          });
                          Utils.printError(context, 'username is empty!');
                          return;
                        }
                        //pass check
                        if (password.isEmpty) {
                          setState(() {
                            passwordInputColor = Colors.red;
                          });
                          Utils.printError(context, 'Password is empty!');
                          return;
                        }
                        if (password2.isEmpty) {
                          setState(() {
                            passwordConfirmInputColor = Colors.red;
                          });
                          Utils.printError(
                            context,
                            'You must confirm your password!',
                          );
                          return;
                        }
                        if (password != password2) {
                          setState(() {
                            passwordInputColor = Colors.red;
                            passwordConfirmInputColor = Colors.red;
                          });
                          Utils.printError(context, 'Passwords do not match.');
                          return;
                        }
                        //email check
                        final emailQuery =
                            await FirebaseFirestore.instance
                                .collection('users')
                                .where('email', isEqualTo: email)
                                .get();
                        if (emailQuery.docs.isNotEmpty) {
                          Utils.printError(
                            context,
                            'That email is already in use.',
                          );
                          setState(() {
                            emailInputColor = Colors.red;
                          });
                          return;
                        }

                        final usernameQuery =
                            await FirebaseFirestore.instance
                                .collection('users')
                                .where('username', isEqualTo: username)
                                .get();
                        //username check
                        if (usernameQuery.docs.isNotEmpty) {
                          Utils.printError(
                            context,
                            'That username is already in use.',
                          );
                          setState(() {
                            usernameInputColor = Colors.red;
                          });
                          return;
                        }

                        //All good
                        setState(() {
                          passwordInputColor = Colors.transparent;
                          emailInputColor = Colors.transparent;
                          usernameInputColor = Colors.transparent;
                        });

                        Utils.printMessage(
                          context,
                          "Thank you for registering!",
                          Colors.green,
                        );
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => MainScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                      ),
                      child: const Text(
                        'Sign Up',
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
