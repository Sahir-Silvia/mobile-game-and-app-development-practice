# Week 05 — Mobile Game and App Development

DigiSkills Batch-05, Week 5 (Quiz week). Lessons 84–91.
Progress: COMPLETE 28 Dec 2026 — lessons 84–91 green on LMS (8/8). Quiz No.2 submitted 10/10 on 28 Dec 2026.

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

## Batch 2 — Lessons 88–91 (28 Dec 2026)

- 88 Updating & Searching Data In The Sqflite Database
- 89 Deleting Data In Sqflite
- 90 Case Study: Build An App With Sqflite & Search Function
- 91 Explained Firebase & Sqflite Services

### Practice: `sqflite_notes_app/` extended (full CRUD + search case study)

- `updateNote` (`db.update` where id = ?) and `deleteNote` (`db.delete` where id = ?) added to the repository + in-memory fake.
- UI: tap a note to load it into the form and save with Update Note; delete icon per note; live search stays (case study complete).
- `lib/services/storage_services.dart` (Lesson 91): Firebase vs Sqflite comparison + `chooseStorage` rule (cloud sync/accounts -> Firebase; local/offline -> Sqflite), shown in an in-app dialog. No Firebase project/config in this environment - explained/compared, not connected.

Verified 28 Dec 2026: `flutter analyze` — No issues found. `flutter test` — 12/12 passed (Batch 1 six + update/search, delete, storage-choice rule, UI edit, UI delete, Firebase vs Sqflite dialog). Real sqflite DB not run on device/emulator.
