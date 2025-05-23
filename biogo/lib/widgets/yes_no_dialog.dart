import 'package:biogo/widgets/custom_button.dart';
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
            customButton(
              label: "No",
              darkMode: darkMode,
              width: 100,
              onPressed: () => Navigator.of(context).pop(false),
            ),
            SizedBox(width: 18),
            customButton(
              label: "Yes",
              darkMode: darkMode,
              width: 100,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        )
      ],
    ),
  ) ?? false;
}
