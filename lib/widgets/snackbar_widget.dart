import 'package:flutter/material.dart';

class AppSnackbar {
  static void showSuccess(BuildContext context, String message) {
    _show(context, message, Colors.green);
  }

  static void showError(BuildContext context, String message) {
    _show(context, message, Colors.red);
  }

  static void showInfo(BuildContext context, String message) {
    _show(context, message, const Color(0xFF6C63FF));
  }

  static void showWarning(BuildContext context, String message) {
    _show(context, message, Colors.orange);
  }

  static void _show(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(_getIcon(color), color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: Duration(seconds: color == Colors.red ? 4 : 3),
      ),
    );
  }

  static IconData _getIcon(Color color) {
    if (color == Colors.green) return Icons.check_circle_outline;
    if (color == Colors.red) return Icons.error_outline;
    if (color == Colors.orange) return Icons.warning_amber_outlined;
    return Icons.info_outline;
  }
}
