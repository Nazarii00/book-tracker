import 'package:flutter/material.dart';
import 'package:book_tracker/models/note.dart';
import 'package:book_tracker/repositories/note_repository.dart';

enum NotesState { initial, loading, loaded, error }

class NotesProvider extends ChangeNotifier {
  final NoteRepository _noteRepository = NoteRepository();

  List<Note> _notes = [];
  NotesState _state = NotesState.initial;
  String? _errorMessage;

  List<Note> get notes => _notes;
  NotesState get state => _state;
  String? get errorMessage => _errorMessage;

  Future<void> loadNotes(String bookId) async {
    _state = NotesState.loading;
    notifyListeners();

    try {
      _notes = await _noteRepository.getNotesByBookId(bookId);
      _state = NotesState.loaded;
      _errorMessage = null;
    } catch (e) {
      _state = NotesState.error;
      _errorMessage = 'Помилка завантаження нотаток: $e';
    }

    notifyListeners();
  }

  Future<void> addNote(NoteUpsert note) async {
    try {
      final newNote = await _noteRepository.addNote(note);
      _notes.add(newNote);
      _state = NotesState.loaded;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _state = NotesState.error;
      _errorMessage = 'Не вдалося додати нотатку: $e';
      notifyListeners();
    }
  }

  Future<void> upsertNote(NoteUpsert note) async {
    try {
      final upsertedNote = await _noteRepository.upsertNote(note);

      final index = _notes.indexWhere((n) => n.id == upsertedNote.id);
      if (index != -1) {
        _notes[index] = upsertedNote;
      } else {
        _notes.add(upsertedNote);
      }

      _state = NotesState.loaded;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _state = NotesState.error;
      _errorMessage = 'Не вдалося зберегти нотатку: $e';
      notifyListeners();
    }
  }

  Future<void> updateNote(Note note) async {
    try {
      final updatedNote = await _noteRepository.updateNote(note);
      final index = _notes.indexWhere((n) => n.id == note.id);
      if (index != -1) _notes[index] = updatedNote;
      _state = NotesState.loaded;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _state = NotesState.error;
      _errorMessage = 'Не вдалося оновити нотатку: $e';
      notifyListeners();
    }
  }

  Future<void> deleteNote(String id) async {
    try {
      await _noteRepository.deleteNote(id);
      _notes.removeWhere((n) => n.id == id);
      _state = NotesState.loaded;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _state = NotesState.error;
      _errorMessage = 'Не вдалося видалити нотатку: $e';
      notifyListeners();
    }
  }

  List<Note> notesForBook(String bookId) {
    return _notes.where((n) => n.bookId == bookId).toList();
  }
}