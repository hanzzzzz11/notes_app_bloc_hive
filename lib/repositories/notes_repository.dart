import 'package:hive/hive.dart';

import '../models/note.dart';

class NotesRepository {
  final Box<Map> notesBox;

  NotesRepository(this.notesBox);

  Future<void> saveNote(Note note) async {
    final id = note.id ?? DateTime.now().microsecondsSinceEpoch.toString();

    final savedNote = note.copyWith(id: id);

    await notesBox.put(id, savedNote.toMap());
  }

  List<Note> getAllNotes() {
    final notes = notesBox.values.map((map) => Note.fromMap(map)).toList();

    notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return notes;
  }

  Future<void> deleteNote(String id) async {
    await notesBox.delete(id);
  }
}
