import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/note.dart';

/// What the UI needs from storage. The real implementation is sqflite;
/// tests inject an in-memory fake with the same behaviour.
abstract class NoteRepository {
  Future<int> insertNote(Note note);
  Future<List<Note>> getAllNotes();
  Future<List<Note>> searchNotes(String query);

  /// Lesson 88: update an existing record; returns rows affected.
  Future<int> updateNote(Note note);

  /// Lesson 89: delete a record by id; returns rows affected.
  Future<int> deleteNote(int id);
}

/// Sqflite implementation (Lessons 84-91):
/// - Lesson 84: Sqflite basics — local SQLite database inside the app.
/// - Lesson 85: create the database file and the `notes` table in onCreate.
/// - Lesson 86: insert records with `db.insert`.
/// - Lesson 87: search records with a `WHERE ... LIKE ?` query.
class SqfliteNoteRepository implements NoteRepository {
  SqfliteNoteRepository({this.databaseName = 'notes.db'});

  final String databaseName;
  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null) return existing;
    final databasesPath = await getDatabasesPath();
    final db = await openDatabase(
      p.join(databasesPath, databaseName),
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE notes('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'title TEXT NOT NULL, '
          'body TEXT NOT NULL'
          ')',
        );
      },
    );
    _database = db;
    return db;
  }

  @override
  Future<int> insertNote(Note note) async {
    final db = await database;
    return db.insert(
      'notes',
      note.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<Note>> getAllNotes() async {
    final db = await database;
    final rows = await db.query('notes', orderBy: 'id DESC');
    return rows.map(Note.fromMap).toList();
  }

  @override
  Future<List<Note>> searchNotes(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return getAllNotes();
    final db = await database;
    final rows = await db.query(
      'notes',
      where: 'title LIKE ? OR body LIKE ?',
      whereArgs: ['%$trimmed%', '%$trimmed%'],
      orderBy: 'id DESC',
    );
    return rows.map(Note.fromMap).toList();
  }

  @override
  Future<int> updateNote(Note note) async {
    final db = await database;
    return db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  @override
  Future<int> deleteNote(int id) async {
    final db = await database;
    return db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}

/// In-memory fake used by widget tests (no device/emulator in this VM).
/// Mirrors the sqflite behaviour: auto-increment ids, newest first,
/// case-insensitive LIKE search over title and body.
class InMemoryNoteRepository implements NoteRepository {
  final List<Note> _notes = [];
  int _nextId = 1;

  @override
  Future<int> insertNote(Note note) async {
    final saved = note.copyWith(id: _nextId++);
    _notes.insert(0, saved);
    return saved.id!;
  }

  @override
  Future<List<Note>> getAllNotes() async => List.unmodifiable(_notes);

  @override
  Future<List<Note>> searchNotes(String query) async {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return getAllNotes();
    return _notes
        .where(
          (n) =>
              n.title.toLowerCase().contains(trimmed) ||
              n.body.toLowerCase().contains(trimmed),
        )
        .toList();
  }
  @override
  Future<int> updateNote(Note note) async {
    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index == -1) return 0;
    _notes[index] = note;
    return 1;
  }

  @override
  Future<int> deleteNote(int id) async {
    final before = _notes.length;
    _notes.removeWhere((n) => n.id == id);
    return before - _notes.length;
  }
}
