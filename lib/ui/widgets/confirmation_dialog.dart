import 'package:flutter/material.dart';

Future<bool> confirmDelete(BuildContext context, String title) async {
  const navy = Color(0xFF102F47);
  const danger = Color(0xFFB42318);

  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text(
          'Delete item?',
          style: TextStyle(color: navy, fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Remove "$title"? This cannot be undone.',
          style: const TextStyle(color: navy),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel', style: TextStyle(color: navy)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: danger,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      );
    },
  );

  return result ?? false;
}
