import 'package:biogo/main.dart';
import 'package:biogo/widgets/CustomInput.dart';
import 'package:biogo/widgets/custom_button.dart';
import 'package:biogo/widgets/reauthentication_dialog.dart';
import 'package:biogo/widgets/yes_no_dialog.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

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

  String? usernameError;
  String? emailError;
  String? passwordError;
  String? confirmPasswordError;

  bool isUsernameChanged = false;
  bool isEmailChanged = false;
  bool isPasswordChanged = false;

  @override
  void initState() {
    super.initState();
    loadUserData();

    // Input Listeners
    _usernameController.addListener(() {
      setState(() {
        isUsernameChanged = _usernameController.text.trim() != username;
      });
    });

    _emailController.addListener(() {
      setState(() {
        isEmailChanged = _emailController.text.trim() != email;
      });
    });

    void updatePasswordChangedState() {
      isPasswordChanged = _passwordController.text.isNotEmpty || _confirmPasswordController.text.isNotEmpty;
    }

    _passwordController.addListener(() {
      setState(() => updatePasswordChangedState());
    });
    _confirmPasswordController.addListener(() {
      setState(() => updatePasswordChangedState());
    });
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
    usernameError = null; // Reset error

    String newUsername = _usernameController.text.trim();
    if (newUsername.isEmpty) {
      setState(() {
        usernameError = 'Username cannot be empty.';
      });
      return;
    }

    if (newUsername == username) {
      setState(() {
        usernameError = null;
      });
      return; // no change
    }

    // Check if username is taken
    final existing = await FirebaseFirestore.instance
        .collection('users')
        .where('username', isEqualTo: newUsername)
        .get();

    if (existing.docs.isNotEmpty) {
      setState(() {
        usernameError = 'This username is already taken.';
      });
      return;
    }

    bool confirmed = await showUpdateConfirmationDialog(
      context: context,
      field: "username",
      darkMode: widget.darkMode,
    );

    if (!confirmed) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .update({'username': newUsername});

    setState(() {
      username = newUsername;
      usernameError = null;
      isUsernameChanged = false;
    });
    
    FocusScope.of(context).unfocus();
  }

  Future<void> updateEmailWithVerification() async {
    usernameError = null; // Reset error

    String newEmail = _emailController.text.trim();
    if (newEmail == user!.email) return;

    if (newEmail.isEmpty) {
      setState(() {
        emailError = 'Email cannot be empty.';
      });
      return;
    }

    final confirmed = await showUpdateConfirmationDialog(
      context: context,
      field: "email",
      darkMode: widget.darkMode,
    );
    if (!confirmed) return;

    final reauthenticated = await showReauthenticationDialog(
      context: context,
      email: user!.email!,
      darkMode: widget.darkMode,
    );
    if (!reauthenticated) return;

    try {
      await user!.verifyBeforeUpdateEmail(newEmail);

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .update({'email': newEmail});

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("A verification email has been sent to $newEmail."),
        ),
      );
    } on FirebaseAuthException catch (e) {
      String message = switch (e.code) {
        'email-already-in-use' => "This email is already in use.",
        'invalid-email' => "Invalid email address.",
        'requires-recent-login' => "Please re-authenticate.",
        _ => "Error: ${e.message}"
      };
      setState(() => emailError = message);
    }

    setState(() {
      isEmailChanged = false;
    });

    FocusScope.of(context).unfocus();
  }

  Future<void> updatePasswordWithReauthentication() async {
    // Reset errors
    passwordError = null;
    confirmPasswordError = null;

    String newPassword = _passwordController.text.trim();
    String newPasswordConfirmation = _confirmPasswordController.text.trim();

    // Check if passwords are empty
    if (newPassword.isEmpty) {
      setState(() {
        passwordError = 'Password cannot be empty.';
      });
      return;
    }
    if (newPasswordConfirmation.isEmpty) {
      setState(() {
        confirmPasswordError = 'Password confirmation cannot be empty.';
      });
      return;
    }

    // Check if password and confirmation match
    if (newPassword != newPasswordConfirmation) {
      setState(() {
        confirmPasswordError = 'Password confirmation must match';
      });
      return;
    }

    final confirmed = await showUpdateConfirmationDialog(
      context: context,
      field: "password",
      darkMode: widget.darkMode,
    );
    if (!confirmed) return;

    final reauthenticated = await showReauthenticationDialog(
      context: context,
      email: user!.email!,
      darkMode: widget.darkMode,
    );
    if (!reauthenticated) return;

    try {
      await user!.updatePassword(newPassword);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Password updated successfully.")),
      );
    } on FirebaseAuthException catch (e) {
      String message = switch (e.code) {
        'weak-password' => "Password is too weak.",
        'requires-recent-login' => "Please re-authenticate.",
        _ => "Error: ${e.message}"
      };
      setState(() => passwordError = message);
    }

    // Clear inputs
    _passwordController.text = "";
    _confirmPasswordController.text = "";

    setState(() {
      isUsernameChanged = false;
    });

    FocusScope.of(context).unfocus();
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
                        errorText: usernameError,
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: customButton(
                          label: "Save Username",
                          darkMode: widget.darkMode,
                          onPressed: updateUsername,
                          width: 180,
                          enabled: isUsernameChanged,
                        ),
                      ),                      
                      const SizedBox(height: 18),
                      CustomInput(
                        controller: _emailController,
                        label: "Email",
                        inputColor: Colors.transparent,
                        darkMode: widget.darkMode,
                        errorText: emailError,
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: customButton(
                          label: "Save Email",
                          darkMode: widget.darkMode,
                          onPressed: updateEmailWithVerification,
                          width: 180,
                          enabled: isEmailChanged,
                        )
                      ),
                      const SizedBox(height: 18),
                      CustomInput(
                        controller: _passwordController,
                        label: "New Password",
                        inputColor: inputColor,
                        obscureText: true,
                        darkMode: widget.darkMode,
                        errorText: passwordError,
                      ),
                      const SizedBox(height: 8),
                      CustomInput(
                        controller: _confirmPasswordController,
                        label: "Confirm New Password",
                        inputColor: inputColor,
                        obscureText: true,
                        darkMode: widget.darkMode,
                        errorText: confirmPasswordError,
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: customButton(
                          label: "Save Password",
                          darkMode: widget.darkMode,
                          onPressed: updatePasswordWithReauthentication,
                          width: 180,
                          enabled: isPasswordChanged,
                        )
                      ),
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
