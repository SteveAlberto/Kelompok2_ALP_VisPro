import 'package:c_metric/app/app_theme.dart';
import 'package:flutter/material.dart';

class AppSnackBar {
  static void showSuccess(BuildContext context, String message) {
    _show(context, message, AppTheme.success);
  }

  static void showError(BuildContext context, String message) {
    _show(context, message, AppTheme.danger);
  }

  static void showInfo(BuildContext context, String message) {
    _show(context, message, AppTheme.textPrimary);
  }

  static void _show(BuildContext context, String message, Color background) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: background,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
