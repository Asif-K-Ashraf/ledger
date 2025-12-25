import 'package:flutter/material.dart';

Future<bool?> ConfirmationPopup({
  required BuildContext context,
  required String title,
  required String message,
  String confirmText = "Delete",
  String cancelText = "Cancel",
  Color confirmColor = Colors.red,
}) async {
  return showDialog<bool>(
    context: context,
    builder: (BuildContext ctx) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false), // Return false when canceled
            child: Text(cancelText),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true), // Return true when confirmed
            child: Text(confirmText, style: TextStyle(color: confirmColor)),
          ),
        ],
      );
    },
  );
}
