import 'package:flutter/material.dart';

class Utils {
  static void printError(BuildContext context, String error) {
    printMessage(context, error, Colors.red);
  }

  static void printMessage(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: Duration(seconds: 5),
      ),
    );
  }
}
