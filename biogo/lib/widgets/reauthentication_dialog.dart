import 'package:biogo/widgets/CustomInput.dart';
import 'package:biogo/widgets/custom_button.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

Future<bool> showReauthenticationDialog({
  required BuildContext context,
  required String email,
  required bool darkMode,
}) async {
  final TextEditingController _passwordController = TextEditingController();
  bool success = false;
  String? errorText;

  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return StatefulBuilder(builder: (context, setState) {
        return AlertDialog(
          backgroundColor: darkMode ? const Color(0xFF1F1D47) : Colors.white,
          title: Text(
            "Re-authenticate",
            style: TextStyle(
              color: darkMode ? Colors.white : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Please confirm your password to continue.",
                style: GoogleFonts.montserrat(
                  color: darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 12),
              CustomInput(
                controller: _passwordController,
                label: "Password",
                obscureText: true,
                inputColor: Colors.transparent,
                darkMode: darkMode,
                errorText: errorText,
              )
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Cancel",
                style: GoogleFonts.montserrat(
                  color: darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            customButton(
              label: "Confirm",
              darkMode: darkMode,
              onPressed: () async {
                try {
                  final credential = EmailAuthProvider.credential(
                    email: email,
                    password: _passwordController.text.trim(),
                  );
                  await FirebaseAuth.instance.currentUser!
                      .reauthenticateWithCredential(credential);
                  success = true;
                  Navigator.pop(context);
                } on FirebaseAuthException catch (e) {
                  setState(() {
                    if (e.code == 'wrong-password') {
                      errorText = "Wrong password.";
                    } else {
                      errorText = e.message;
                    }
                  });
                }
              },
            ),
          ],
        );
      });
    },
  );

  return success;
}
