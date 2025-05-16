import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

Future<bool> showUpdateConfirmationDialog({
  required BuildContext context,
  required String field,
  required bool darkMode,
}) async {
  return await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      title: Text(
        "Update $field?",
        style: GoogleFonts.montserrat(
          color: darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0),
          fontWeight: FontWeight.w700,
          fontSize: 20,
        ),
        textAlign: TextAlign.center,
      ),
      backgroundColor: darkMode? const Color.fromRGBO(32, 30, 80, 1.0) : Colors.white,
      content: Text(
        "Are you sure you want to update your $field?",
        style: GoogleFonts.montserrat(
          color: darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0),
          fontWeight: FontWeight.w500,
          fontSize: 16,
        ),
        textAlign: TextAlign.center,
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _dialogButton(
              label: "No",
              darkMode: darkMode,
              onPressed: () => Navigator.of(context).pop(false),
            ),
            SizedBox(width: 12),
            _dialogButton(
              label: "Yes",
              darkMode: darkMode,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        )
      ],
    ),
  ) ?? false;
}


Widget _dialogButton({
  required String label,
  required bool darkMode,
  required VoidCallback onPressed,
}) {
  return Container(
    width: 90,
    height: 40,
    padding: EdgeInsets.all(4),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFF307BDD), Color(0xFF5FBF00)],
      ),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Container(
      decoration: BoxDecoration(
        color: darkMode ? const Color.fromRGBO(32, 30, 80, 1.0) : Colors.white ,
        borderRadius: BorderRadius.circular(19),
      ),
      child: TextButton(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
          padding: EdgeInsets.zero,
        ),
        onPressed: onPressed,
        child: Text(
          label,
          style: GoogleFonts.montserrat(
            color: darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0),
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    ),
  );
}
