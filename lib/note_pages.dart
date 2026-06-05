import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/note_database.dart';

class NotePage extends StatefulWidget {
  const NotePage({super.key});

  @override
  State<NotePage> createState() => _NotePageState();
}

class _NotePageState extends State<NotePage> {
  final textController = TextEditingController();

  // ================= CREATE / UPDATE DIALOG =================
  void openNoteDialog({int? id, String? oldText}) {
    if (oldText != null) {
      textController.text = oldText;
    } else {
      textController.clear();
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(id == null ? "Create Note" : "Update Note"),
        content: TextField(
          controller: textController,
          decoration: InputDecoration(hintText: "Enter note"),
        ),
        actions: [
          TextButton(
            onPressed: () {
              textController.clear();
              Navigator.pop(context);
            },
            child: Text("Cancel"),
          ),

          ElevatedButton(
            onPressed: () {
              final text = textController.text;

              if (id == null) {
                context.read<NoteDatabase>().addNote(text);
              } else {
                context.read<NoteDatabase>().updateNote(id, text);
              }

              textController.clear();
              Navigator.pop(context);
            },
            child: Text("Save"),
          ),
        ],
      ),
    );
  }

  // ================= DELETE =================
  void deleteNote(int id) {
    context.read<NoteDatabase>().deleteNote(id);
  }

  @override
  Widget build(BuildContext context) {
    final db = context.watch<NoteDatabase>();
    final notes = db.currentNotes;

    return Scaffold(
      appBar: AppBar(title: Text('Notes')),

      // CREATE BUTTON
      floatingActionButton: FloatingActionButton(
        onPressed: () => openNoteDialog(),
        child: Icon(Icons.add),
      ),

      // READ NOTES
      body: notes.isEmpty
          ? Center(child: Text("No notes yet"))
          : ListView.builder(
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];

                return ListTile(
                  title: Text(note.text),

                  // UPDATE + DELETE
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit),
                        onPressed: () {
                          openNoteDialog(id: note.id, oldText: note.text);
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.delete),
                        onPressed: () => deleteNote(note.id),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
