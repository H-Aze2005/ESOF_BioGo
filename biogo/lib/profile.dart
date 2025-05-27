import 'package:biogo/main.dart';
import 'package:biogo/widgets/custom_input.dart';
import 'package:biogo/widgets/custom_button.dart';
import 'package:biogo/widgets/reauthentication_dialog.dart';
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

  String? usernameError;
  String? emailError;
  String? passwordError;
  String? confirmPasswordError;

  bool isUsernameChanged = false;
  bool isEmailChanged = false;
  bool isPasswordChanged = false;

  int? selectedAvatarId;
  String? selectedAvatarUrl;
  int userPoints = 0;
  List<Map<String, dynamic>> avatars = [];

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
          userPoints = userData['points'];
          selectedAvatarId = userData['avatarId'];
          isLoading = false;
        });

        // Load all available avatars
        loadAvatars();
      }
    }
  }
  
  Future<void> loadAvatars() async {
    final snapshot = await FirebaseFirestore.instance.collection('avatars').get();

    setState(() {
      avatars = snapshot.docs
        .map((doc) => doc.data())
        .where((data) => data['id'] != null && data['url'] != null && data['unlockPoints'] != null)
        .toList();
    });

    // Set avatar URL for display
    final selected = avatars.firstWhere(
      (avatar) => avatar['id'] == selectedAvatarId,
      orElse: () => {},
    );
    setState(() {
      selectedAvatarUrl = selected['url'];
    });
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

    // Check if email is taken
    final existing = await FirebaseFirestore.instance
        .collection('users')
        .where('email', isEqualTo: newEmail)
        .get();

    if (existing.docs.isNotEmpty) {
      setState(() {
        emailError = 'This email is already taken.';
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

  Future<void> updateAvatar(Map<String, dynamic> avatar) async {
    if (selectedAvatarId == avatar['id']) return; // Already selected

    bool confirmed = await showUpdateConfirmationDialog(
      context: context,
      field: "avatar",
      darkMode: widget.darkMode,
    );

    if (!confirmed) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .update({'avatarId': avatar['id']});

    setState(() {
      selectedAvatarId = avatar['id'];
      selectedAvatarUrl = avatar['url'];
    });
  }

  @override
  Widget build(BuildContext context) {
    final sortedAvatars = [...avatars]
      ..sort((a, b) => (a['unlockPoints'] ?? 0).compareTo(b['unlockPoints'] ?? 0));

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
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          "Edit Profile",
                          style: GoogleFonts.montserrat(
                            color: widget.darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0),
                            fontWeight: widget.darkMode ? FontWeight.w500 : FontWeight.bold,
                            fontSize: 32
                          ),
                        ),
                      ),                      
                      const SizedBox(height: 24),
                      // Avatar Picker
                      Text(
                        "Choose Avatar",
                        style: GoogleFonts.montserrat(
                          color: widget.darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0),
                          fontWeight: widget.darkMode ? FontWeight.w500 : FontWeight.bold,
                          fontSize: 16
                        ),
                      ),
                      SizedBox(
                        height: 120,
                        child: avatars.isEmpty
                            ? Center(child: CircularProgressIndicator())
                            : ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: sortedAvatars.length,
                                separatorBuilder: (_, __) => const SizedBox(width: 12),
                                itemBuilder: (context, index) {
                                  final avatar = sortedAvatars[index];
                                  final isSelected = avatar['id'] == selectedAvatarId;
                                  final isLocked = avatar['unlockPoints'] > userPoints;

                                  return GestureDetector(
                                    onTap: isLocked ? null : () => updateAvatar(avatar),
                                    child: Column(
                                      children: [
                                        Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            Container(
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                  color: isSelected ? Color(0xFF307BDD) : Colors.transparent,
                                                  width: 4,
                                                ),
                                                shape: BoxShape.circle,
                                              ),
                                              child: CircleAvatar(
                                                backgroundImage: NetworkImage(avatar['url']),
                                                radius: 40,
                                                foregroundColor: isLocked ? Colors.black.withValues(alpha: 0.4) : null,
                                                foregroundImage: isLocked ? null : NetworkImage(avatar['url']),
                                                child: isLocked
                                                    ? Container(
                                                        decoration: BoxDecoration(
                                                          color: Colors.black.withValues(alpha: 0.4),
                                                          shape: BoxShape.circle,
                                                        ),
                                                      )
                                                    : null,
                                              ),
                                            ),
                                            if (isLocked)
                                              const Icon(Icons.lock, color: Colors.white, size: 30),
                                          ],
                                        ),
                                        if (isLocked)
                                          Padding(
                                            padding: const EdgeInsets.only(top: 4),
                                            child: Text(
                                              '${avatar['unlockPoints']} pts',
                                              style: GoogleFonts.montserrat(
                                                color: widget.darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0),
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),
                      const SizedBox(height: 24),
                      // Edit Username
                      CustomInput(
                        controller: _usernameController,
                        label: "Username",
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
                      // Edit Email
                      CustomInput(
                        controller: _emailController,
                        label: "Email",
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
                      // Change Password
                      CustomInput(
                        controller: _passwordController,
                        label: "New Password",
                        obscureText: true,
                        darkMode: widget.darkMode,
                        errorText: passwordError,
                      ),
                      const SizedBox(height: 8),
                      CustomInput(
                        controller: _confirmPasswordController,
                        label: "Confirm New Password",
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
