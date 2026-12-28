# Sqflite Notes App

MGD401 Week 5 (Lessons 84-91): Sqflite basics, creating a database and tables, inserting records, searching records, updating and searching data (88), deleting data (89), case study app with Sqflite and search function (90), Firebase and Sqflite services explained (91).

- `lib/services/database_helper.dart` - sqflite repository (`openDatabase`, `CREATE TABLE notes`, `db.insert`, `LIKE` search, `db.update` where id = ?, `db.delete` where id = ?) + in-memory fake for tests.
- `lib/services/storage_services.dart` - Lesson 91: Firebase (cloud, sync, accounts) vs Sqflite (local, offline) comparison table + `chooseStorage` decision rule. No Firebase project/config exists in this environment, so Firebase is explained/compared, not connected.
- `lib/models/note.dart` - `Note` model (`toMap` / `fromMap` / `copyWith`).
- `lib/main.dart` - insert form, tap a note to edit it (Update Note), delete button per note, live search field, notes list, Firebase vs Sqflite dialog.

Verified 28 Dec 2026: `flutter analyze` clean, `flutter test` 12/12 passed. Real sqflite database not run on a device/emulator - storage behaviour proven via the in-memory fake; the sqflite code path compiles and analyzes clean.
