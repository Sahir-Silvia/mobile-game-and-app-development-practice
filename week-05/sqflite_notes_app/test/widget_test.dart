import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_notes_app/main.dart';
import 'package:sqflite_notes_app/models/note.dart';
import 'package:sqflite_notes_app/services/database_helper.dart';

void main() {
  test('Note toMap/fromMap round-trip, id omitted before insert', () {
    const draft = Note(title: 'Shopping', body: 'Milk and eggs');
    expect(draft.toMap(), {'title': 'Shopping', 'body': 'Milk and eggs'});

    final saved = Note.fromMap({'id': 3, 'title': 'Shopping', 'body': 'Milk'});
    expect(saved.id, 3);
    expect(saved.title, 'Shopping');
    expect(saved.toMap(), {'id': 3, 'title': 'Shopping', 'body': 'Milk'});
  });

  test('in-memory repository inserts with auto-increment ids, newest first',
      () async {
    final repo = InMemoryNoteRepository();
    final firstId = await repo.insertNote(const Note(title: 'A', body: 'one'));
    final secondId =
        await repo.insertNote(const Note(title: 'B', body: 'two'));
    expect(firstId, 1);
    expect(secondId, 2);
    final all = await repo.getAllNotes();
    expect(all.map((n) => n.title), ['B', 'A']);
  });

  test('search matches title or body, case-insensitive, empty = all',
      () async {
    final repo = InMemoryNoteRepository();
    await repo.insertNote(const Note(title: 'Shopping', body: 'Milk'));
    await repo.insertNote(const Note(title: 'Study', body: 'Sqflite search'));
    expect((await repo.searchNotes('shop')).single.title, 'Shopping');
    expect((await repo.searchNotes('SQFLITE')).single.title, 'Study');
    expect(await repo.searchNotes(''), hasLength(2));
    expect(await repo.searchNotes('nothing'), isEmpty);
  });

  testWidgets('insert a note from the UI and see it in the list',
      (tester) async {
    await tester.pumpWidget(
      SqfliteNotesApp(repository: InMemoryNoteRepository()),
    );
    await tester.pumpAndSettle();
    expect(find.text('No notes found.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'First note',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Body'),
      'Stored in sqflite',
    );
    await tester.tap(find.text('Insert Note'));
    await tester.pumpAndSettle();

    expect(find.text('First note'), findsOneWidget);
    expect(find.text('Stored in sqflite'), findsOneWidget);
  });

  testWidgets('search field filters the list', (tester) async {
    final repo = InMemoryNoteRepository();
    await repo.insertNote(const Note(title: 'Shopping', body: 'Milk'));
    await repo.insertNote(const Note(title: 'Study', body: 'Dart'));
    await tester.pumpWidget(SqfliteNotesApp(repository: repo));
    await tester.pumpAndSettle();
    expect(find.text('Shopping'), findsOneWidget);
    expect(find.text('Study'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Search notes'),
      'shop',
    );
    await tester.pumpAndSettle();
    expect(find.text('Shopping'), findsOneWidget);
    expect(find.text('Study'), findsNothing);
  });

  testWidgets('empty title is rejected with a message', (tester) async {
    await tester.pumpWidget(
      SqfliteNotesApp(repository: InMemoryNoteRepository()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Insert Note'));
    await tester.pumpAndSettle();
    expect(find.text('Title is required.'), findsOneWidget);
    expect(find.text('No notes found.'), findsOneWidget);
  });
}
