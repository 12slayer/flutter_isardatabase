import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'note.dart';

class NoteDatabase extends ChangeNotifier {
  static late Isar isar;

  // Initialize database
  static Future<void> initialize() async {
    final dir = await getApplicationDocumentsDirectory();

    isar = await Isar.open([NoteSchema], directory: dir.path);
  }

  // Local cache of notes
  final List<Note> currentNotes = [];

  // CREATE - add new note
  Future<void> addNote(String textFromUser) async {
    final newNote = Note()..text = textFromUser;

    await isar.writeTxn(() async {
      await isar.notes.put(newNote);
    });

    await fetchNotes(); // refresh list
  }

  // READ - fetch all notes
  Future<void> fetchNotes() async {
    final fetchedNotes = await isar.notes.where().findAll();

    currentNotes.clear();
    currentNotes.addAll(fetchedNotes);
    notifyListeners();
  }

  // UPDATE - edit note
  Future<void> updateNote(int id, String newText) async {
    final note = await isar.notes.get(id);

    if (note != null) {
      note.text = newText;

      await isar.writeTxn(() async {
        await isar.notes.put(note);
      });

      await fetchNotes(); // refresh list
    }
  }

  // DELETE - remove note
  Future<void> deleteNote(int id) async {
    await isar.writeTxn(() async {
      await isar.notes.delete(id);
    });

    await fetchNotes(); // refresh list
  }
}
