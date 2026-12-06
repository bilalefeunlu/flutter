import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

void showAppMessage(
  BuildContext context,
  String message, {
  bool error = false,
}) {
  final scheme = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: error
            ? const Color(0xFFEF4444)
            : scheme.inverseSurface,
        duration: const Duration(seconds: 3),
      ),
    );
}

void lightTap() {
  HapticFeedback.lightImpact();
}
