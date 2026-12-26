/// A single record stored in the `notes` table (Lessons 84-87).
class Note {
  const Note({this.id, required this.title, required this.body});

  final int? id;
  final String title;
  final String body;

  /// Row map for sqflite `insert` (Lesson 86). `id` is omitted when null so
  /// SQLite AUTOINCREMENT assigns it.
  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'title': title,
      'body': body,
    };
  }

  factory Note.fromMap(Map<String, Object?> map) {
    return Note(
      id: map['id'] as int?,
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
    );
  }

  Note copyWith({int? id, String? title, String? body}) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
    );
  }
}
