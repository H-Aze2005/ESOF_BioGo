import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

Widget customButton({
  required String label,
  required bool darkMode,
  required VoidCallback onPressed,
  double width = 150,
  bool enabled = true
}) {
  return Container(
    width: width,
    height: 40,
    padding: enabled ? EdgeInsets.all(4) : EdgeInsets.all(2),
    decoration: BoxDecoration(
      gradient: enabled
          ? const LinearGradient(
              colors: [Color(0xFF307BDD), Color(0xFF5FBF00)],
            )
          : const LinearGradient(
              colors: [Colors.grey, Colors.grey],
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
        onPressed: enabled ? onPressed : null,
        child: Text(
          label,
          style: GoogleFonts.montserrat(
            color: darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0),
            fontWeight: darkMode ? FontWeight.w500 : FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    ),
  );
}
