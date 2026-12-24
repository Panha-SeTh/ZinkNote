//seth

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zinknote/main.dart';
import 'package:zinknote/model/task_priority.dart';
import 'package:zinknote/ui/notes/notes_screen.dart';
import 'package:zinknote/ui/priority/priority_screen.dart';
import 'package:zinknote/ui/tasks/tasks_screen.dart';

void main() {
  testWidgets('Tasks and Priority show the same open work on a phone', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ZinknoteApp());
    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();
    final service = tester
        .widget<TasksScreen>(find.byType(TasksScreen))
        .service;
    final task = service.createTask(
      'Finish assignment 3',
      dueDate: DateTime.now(),
      priority: TaskPriority.high,
    );
    final first = service.addSubtask(task.id, 'Read');
    service.addSubtask(task.id, 'Write');
    service.addSubtask(task.id, 'Submit');
    service.setSubtaskCompleted(task.id, first.id, true);
    service.createTask('Write lab report', priority: TaskPriority.medium);
    service.createTask('Read chapter 4', priority: TaskPriority.low);
    for (final title in ['Review', 'Plan']) {
      service.setTaskCompleted(service.createTask(title).id, true);
    }

    await tester.tap(find.text('Priority'));
    await tester.pumpAndSettle();
    expect(find.text('3 open tasks'), findsOneWidget);
    expect(find.text('1 task'), findsNWidgets(3));
    for (final label in ['High', 'Medium', 'Low']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(
      find.textContaining('1 of 3 subtasks', findRichText: true),
      findsOneWidget,
    );
    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();
    expect(find.text('2 of 5 tasks done'), findsOneWidget);
    expect(find.text('40%'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pumpAndSettle();
    expect(find.text('Review'), findsOneWidget);
  });

  testWidgets('Notes keeps the add button above the tabs on a small phone', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ZinknoteApp());
    final add = tester.getRect(find.byType(FloatingActionButton));
    expect(add.center.dx, greaterThan(240));
    expect(
      add.bottom,
      lessThan(tester.getTopLeft(find.byIcon(Icons.article_outlined)).dy),
    );
    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(find.text('New note'), findsNothing);
  });

  testWidgets('a task can be created and completed from Priority', (
    tester,
  ) async {
    await tester.pumpWidget(const ZinknoteApp());
    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('New task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Read chapter one');
    await tester.tap(find.text('Create task'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Priority'));
    await tester.pumpAndSettle();
    expect(find.text('Read chapter one'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.radio_button_unchecked));
    await tester.pumpAndSettle();
    expect(find.text('No open tasks. Create one in Tasks.'), findsOneWidget);

    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 1 task done'), findsOneWidget);
  });

  testWidgets('saved notes can be found by body text', (tester) async {
    await tester.pumpWidget(const ZinknoteApp());
    await tester.tap(find.byTooltip('New note'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Reading');
    await tester.enterText(find.byType(TextField).last, 'Chapter one');
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'missing');
    await tester.pump();
    expect(find.text('No notes match your search.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'chapter');
    await tester.pump();
    expect(find.text('Reading'), findsOneWidget);
  });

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
