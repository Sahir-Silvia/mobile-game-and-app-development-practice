# Sqflite Notes App

MGD401 Week 5, Batch 1 (Lessons 84–87): Sqflite basics, creating a database and tables, inserting records, searching records.

- `lib/services/database_helper.dart` — sqflite repository (`openDatabase`, `CREATE TABLE notes`, `db.insert`, `LIKE` search) + in-memory fake for tests.
- `lib/models/note.dart` — `Note` model (`toMap` / `fromMap`).
- `lib/main.dart` — insert form, search field, notes list.

Verified: `flutter analyze` clean, `flutter test` 6/6 passed (26 Dec 2026).
