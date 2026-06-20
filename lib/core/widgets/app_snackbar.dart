import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum SnackType { success, error, info }

/// Helper for showing consistent, typed snackbars.
class AppSnackbar {
  AppSnackbar._();

  static void show(
    BuildContext context,
    String message, {
    SnackType type = SnackType.info,
  }) {
    final Color color = switch (type) {
      SnackType.success => AppColors.success,
      SnackType.error => AppColors.error,
      SnackType.info => AppColors.primary,
    };
    final IconData icon = switch (type) {
      SnackType.success => Icons.check_circle_outline,
      SnackType.error => Icons.error_outline,
      SnackType.info => Icons.info_outline,
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: <Widget>[
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: color,
        ),
      );
  }
}
