import 'package:material_ui/material_ui.dart';

import 'models/note.dart';
import 'services/database_helper.dart';
import 'services/storage_services.dart';

void main() {
  runApp(SqfliteNotesApp(repository: SqfliteNoteRepository()));
}

/// Week 5 (Lessons 84-91): Sqflite notes case study — create database/table,
/// insert, search, update (88) and delete (89) records, full app with
/// search function (90), Firebase vs Sqflite services explained (91).
class SqfliteNotesApp extends StatelessWidget {
  const SqfliteNotesApp({super.key, required this.repository});

  final NoteRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sqflite Notes',
      home: NotesPage(repository: repository),
    );
  }
}

class NotesPage extends StatefulWidget {
  const NotesPage({super.key, required this.repository});

  final NoteRepository repository;

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _searchController = TextEditingController();
  List<Note> _notes = const [];
  bool _loading = true;
  Note? _editing;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final notes = await widget.repository.searchNotes(_searchController.text);
    if (!mounted) return;
    setState(() {
      _notes = notes;
      _loading = false;
    });
  }

  Future<void> _addNote() async {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title is required.')),
      );
      return;
    }
    final editing = _editing;
    if (editing == null) {
      await widget.repository.insertNote(Note(title: title, body: body));
    } else {
      // Lesson 88: updating data in the Sqflite database.
      await widget.repository
          .updateNote(editing.copyWith(title: title, body: body));
    }
    _editing = null;
    _titleController.clear();
    _bodyController.clear();
    await _load();
  }

  void _startEdit(Note note) {
    setState(() {
      _editing = note;
      _titleController.text = note.title;
      _bodyController.text = note.body;
    });
  }

  Future<void> _deleteNote(Note note) async {
    // Lesson 89: deleting data in Sqflite.
    await widget.repository.deleteNote(note.id!);
    if (_editing?.id == note.id) {
      _editing = null;
      _titleController.clear();
      _bodyController.clear();
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sqflite Notes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_outlined),
            tooltip: 'Firebase vs Sqflite',
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Firebase vs Sqflite'),
                content: Text(
                  firebaseVsSqflite.entries
                      .map((e) =>
                          '${e.key}: Sqflite = ${e.value['sqflite']}; '
                          'Firebase = ${e.value['firebase']}')
                      .join('\n'),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('OK'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: _bodyController,
              decoration: const InputDecoration(labelText: 'Body'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _addNote,
              child: Text(_editing == null ? 'Insert Note' : 'Update Note'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Search notes',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (_) => _load(),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _notes.isEmpty
                  ? const Center(child: Text('No notes found.'))
                  : ListView.builder(
                      itemCount: _notes.length,
                      itemBuilder: (context, index) {
                        final note = _notes[index];
                        return ListTile(
                          leading: CircleAvatar(child: Text('${note.id}')),
                          title: Text(note.title),
                          subtitle: Text(note.body),
                          onTap: () => _startEdit(note),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete),
                            tooltip: 'Delete note',
                            onPressed: () => _deleteNote(note),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
