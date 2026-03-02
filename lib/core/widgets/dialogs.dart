import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class Dialogs {
  static Widget confirmDeleteDialog({
    required BuildContext context,
    required String title,
    required String content,
    required String confirmText,
    required String cancelText,
    required VoidCallback onConfirm,
  }) {
    return CupertinoAlertDialog(
      title: Column(
        spacing: 16,
        children: [
          Icon(
            FontAwesomeIcons.triangleExclamation,
            color: Colors.red,
            size: 48,
          ),
          Text(title),
        ],
      ),
      content: Padding(
        padding: const EdgeInsets.only(top: 16.0),
        child: Text(content),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelText),
        ),
        TextButton(
          onPressed: onConfirm,
          child: Text(confirmText, style: TextStyle(color: Colors.red)),
        ),
      ],
    );
  }
}
