import 'package:flutter/material.dart';
import 'package:book_tracker/providers/notes_provider.dart';
import 'package:book_tracker/models/note.dart';
import 'package:provider/provider.dart';
import 'package:book_tracker/widgets/note_modal.dart';
import 'package:book_tracker/widgets/note_card.dart';

class NotesPage extends StatefulWidget {
  final String bookId;
  final String bookTitle;

  const NotesPage({super.key, required this.bookId, required this.bookTitle});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotesProvider>().loadNotes(widget.bookId);
    });
  }

  List<Note> _filterNotes(List<Note> notes) {
    final query = _searchController.text.toLowerCase();
    if (query.isEmpty) return notes;

    return notes
        .where((note) =>
            note.title.toLowerCase().contains(query) ||
            note.text.toLowerCase().contains(query))
        .toList();
  }

  void _showAddNoteModal({Note? existingNote}) {
    showDialog(
      context: context,
      builder: (_) => NoteModal(
        title: existingNote?.title ?? '',
        text: existingNote?.text ?? '',
        onClose: () => Navigator.pop(context),
        onSave: (title, text) async {
          try {
            final noteUpsert = NoteUpsert(
              id: existingNote?.id,
              bookId: widget.bookId,
              title: title.trim().isEmpty ? "Untitled" : title.trim(),
              text: text.trim(),
            );

            await context.read<NotesProvider>().upsertNote(noteUpsert);
            Navigator.pop(context);
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Не вдалося зберегти нотатку: $e')),
            );
          }
        },
      ),
    );
  }

  Future<void> _confirmDeleteNote(Note note) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Видалити нотатку?'),
        content: Text('Ви впевнені, що хочете видалити "${note.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            style: TextButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: const Text('Скасувати'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: const Text('Видалити'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      try {
        await context.read<NotesProvider>().deleteNote(note.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Нотатку видалено')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Не вдалося видалити нотатку: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final notes = context.watch<NotesProvider>().notesForBook(widget.bookId);
    final filteredNotes = _filterNotes(notes);

    return Scaffold(
      appBar: AppBar(
        title: Text('Notes ${widget.bookTitle}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                suffixIcon: const Icon(Icons.search),
                hintText: 'Search notes...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: filteredNotes.isEmpty
                  ? const Center(child: Text("No notes found."))
                  : ListView.builder(
                itemCount: filteredNotes.length,
                itemBuilder: (context, index) {
                  final note = filteredNotes[index];

                  return NoteCard(
                    note: note,
                    onTap: () => _showAddNoteModal(existingNote: note),
                    onDelete: () => _confirmDeleteNote(note),
                  );
                },
              ),
            ),

            SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.only(bottom: 32.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _showAddNoteModal,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "Add New Note",
                    style: TextStyle(
                      height: 1,
                      fontSize: 20,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
