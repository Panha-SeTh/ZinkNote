//seth
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zinknote/model/note.dart';

class NoteTile extends StatelessWidget {
  final Note note;
  final void Function() onTap;
  const NoteTile({super.key, required this.note, required this.onTap});
  String dateLabel(BuildContext context) {
    final now = DateTime.now();
    final date = note.updatedAt.toLocal();
    if (DateUtils.isSameDay(date, now)) {
      return 'Today  ·  ${TimeOfDay.fromDateTime(date).format(context)}';
    }
    if (DateUtils.isSameDay(date, DateTime(now.year, now.month, now.day - 1))) {
      return 'Yesterday';
    }
    return DateFormat(date.year == now.year ? 'd MMM' : 'd MMM y').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
          side: const BorderSide(color: Color(0xFFDCE8F1)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              note.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF173B58),
                fontWeight: FontWeight.w500,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              note.body.trim().isEmpty
                  ? 'No additional text'
                  : note.body.trim(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF506D86),
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              dateLabel(context),
              style: const TextStyle(
                color: Color(0xFF506D86),
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
