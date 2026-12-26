# Week 05 — Mobile Game and App Development

DigiSkills Batch-05, Week 5 (Quiz week). Lessons 84–91.
Progress: Batch 1 done 26 Dec 2026 — lessons 84–87 green on LMS (4/8). Lessons 88–91 remaining (28 Dec batch).

## Batch 1 — Lessons 84–87 (26 Dec 2026)

- 84 What is Sqflite Basics?
- 85 How to Create Database & Tables?
- 86 Inserting Records in Database Tables
- 87 Searching Records from Database Table

### Practice: `sqflite_notes_app/`

A notes app backed by a local SQLite database via the `sqflite` package:

- `lib/services/database_helper.dart` — `SqfliteNoteRepository`: opens `notes.db` with `openDatabase`, creates the `notes` table (`id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, body TEXT`) in `onCreate`, inserts with `db.insert`, searches with `WHERE title LIKE ? OR body LIKE ?`. An `InMemoryNoteRepository` fake with the same behaviour is used by the tests (no device/emulator in this VM).
- `lib/models/note.dart` — `Note` model with `toMap()` / `fromMap()`.
- `lib/main.dart` — title/body form, Insert Note button, live search field, notes list (newest first).

Verified 26 Dec 2026: `flutter analyze` — No issues found. `flutter test` — 6/6 passed (model round-trip, auto-increment insert, search matching, UI insert, UI search filter, empty-title rejection). Real sqflite database not run on a device/emulator — storage behaviour proven via the in-memory fake; the sqflite code path compiles and analyzes clean.
