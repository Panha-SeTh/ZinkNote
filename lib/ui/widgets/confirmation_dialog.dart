//seth
import 'package:material_ui/material_ui.dart';

void showPrompt(BuildContext context, String title, String message) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        backgroundColor: Colors.white,
        title: Text(title),
        content: Text(message),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.lightBlue[200]!,
                foregroundColor: Colors.blueGrey[900]!,
              ),
              onPressed: () => Navigator.pop(context),
              child: Text('OK'),
            ),
          ),
        ],
      );
    },
  );
}

Future<bool> confirmDelete(
  BuildContext context,
  String title, {
  String? item,
}) async {
  final message = item == null
      ? "You can't recover this draft."
      : 'This permanently deletes "$item".';
  bool? result = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        backgroundColor: Colors.white,
        title: Text(title),
        content: Text(message),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.lightBlue[50]!,
              foregroundColor: Colors.blueGrey[900]!,
            ),
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[700]!,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(item == null ? 'Discard' : 'Delete'),
          ),
        ],
      );
    },
  );
  return result == true;
}
