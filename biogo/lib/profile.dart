import 'package:biogo/main.dart';
import 'package:biogo/tags.dart';
import 'package:biogo/widgets/CustomInput.dart';
import 'package:biogo/widgets/yes_no_dialog.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

class ProfilePage extends StatefulWidget {
  final bool darkMode;

  const ProfilePage({ super.key, required this.darkMode });

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  Color inputColor = Colors.transparent;

  User? user = FirebaseAuth.instance.currentUser;
  String email = '';
  String username = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    if (user != null) {
      email = user!.email ?? '';

      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('uid', isEqualTo: user!.uid)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final userData = snapshot.docs.first.data();
        setState(() {
          username = userData['username'] ?? '';
          _usernameController.text = username;
          _emailController.text = email;
          isLoading = false;
        });
      }
    }
  }

  Future<void> updateUsername() async {
    String newUsername = _usernameController.text.trim();
    if (newUsername.isEmpty) return;

    // If the username hasn't changed, no need to proceed
    if (newUsername == username) return;

    // 🔍 Check if username already exists for a different user
    final querySnapshot = await FirebaseFirestore.instance
        .collection('users')
        .where('username', isEqualTo: newUsername)
        .get();

    // Check if username is taken by someone else
    final isTaken = querySnapshot.docs.any((doc) => doc.id != user!.uid);
    if (isTaken) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('This username is already taken.')),
      );
      return;
    }

    // Ask for confirmation of change
    bool confirmed = await showUpdateConfirmationDialog(
      context: context,
      field: "username",
      darkMode: widget.darkMode,
    );

    if (!confirmed) return;

    // Update username in Firestore
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .update({'username': newUsername});

    setState(() {
      username = newUsername;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Username updated successfully!')),
    );
  }

  Future<void> updatePassword() async {
    String newPassword = _passwordController.text.trim();
    if (newPassword.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Password must be at least 6 characters.')),
      );
      return;
    }

    try {
      await user!.updatePassword(newPassword);
      _passwordController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Password updated successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update password: $e')),
      );
    }
  }

  Future<void> saveChanges() async {
    updateUsername();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
          
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: widget.darkMode ? const Color.fromRGBO(32, 30, 80, 1.0) : Colors.white,
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Image.asset('public/blob.png'),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: ListView(
                    children: [
                      const SizedBox(height: 96),
                      Center(
                        child: Image.asset(
                          'public/BioGoLogo.png',
                          width: 180,
                          height: 180,
                        ),
                      ),
                      const SizedBox(height: 48),
                      CustomInput(
                        controller: _usernameController,
                        label: "Username",
                        inputColor: inputColor,
                        darkMode: widget.darkMode,
                      ),
                      const SizedBox(height: 16),
                      CustomInput(
                        controller: _emailController,
                        label: "Email",
                        inputColor: Colors.transparent,
                        readOnly: true,
                        darkMode: widget.darkMode,
                      ),
                      const SizedBox(height: 16),
                      CustomInput(
                        controller: _passwordController,
                        label: "New Password",
                        inputColor: inputColor,
                        obscureText: true,
                        darkMode: widget.darkMode,
                      ),
                      const SizedBox(height: 16),
                      CustomInput(
                        controller: _confirmPasswordController,
                        label: "Confirm New Password",
                        inputColor: inputColor,
                        obscureText: true,
                        darkMode: widget.darkMode,
                      ),
                      const SizedBox(height: 32),
                      Hero(
                        tag: Tags.saveChangesButton,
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
                            onPressed: saveChanges,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                            ),
                            child: Text(
                              'Save Changes',
                              style: GoogleFonts.montserrat(
                                fontSize: 30,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
                // Back Button
                Positioned(
                  top: 20,
                  left: 15,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.darkMode ? const Color.fromRGBO(32, 30, 80, 1.0) : Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: const Color.fromARGB(80, 48, 123, 221),
                          blurRadius: 10,
                          offset: Offset(2, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: Icon(
                        Icons.arrow_back,
                        color: widget.darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0),
                        size: 28
                      ),
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => MainScreen()),
                          (route) => false,
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
