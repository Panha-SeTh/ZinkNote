//seth

import 'package:flutter_test/flutter_test.dart';
import 'package:zinknote/main.dart';
import 'package:zinknote/ui/notes/notes_screen.dart';
import 'package:zinknote/ui/priority/priority_screen.dart';
import 'package:zinknote/ui/tasks/tasks_screen.dart';

void main() {
  testWidgets('switching tabs keeps the same services', (tester) async {
    await tester.pumpWidget(const ZinknoteApp());
    final notes = tester.widget<NotesScreen>(find.byType(NotesScreen));

    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();
    final tasks = tester.widget<TasksScreen>(find.byType(TasksScreen));

    await tester.tap(find.text('Priority'));
    await tester.pumpAndSettle();
    final priority = tester.widget<PriorityScreen>(find.byType(PriorityScreen));
    expect(priority.service, same(tasks.service));

    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();
    final restored = tester.widget<NotesScreen>(find.byType(NotesScreen));
    expect(restored.service, same(notes.service));
  });
}
