import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:book_tracker/models/note.dart';

class NoteRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Note>> getNotesByBookId(String bookId) async {
    final data = await _client
        .from('notes')
        .select()
        .eq('book_id', bookId) as List<dynamic>;

    return data.map((e) => Note.fromMap(e as Map<String, dynamic>)).toList();
  }

  Future<Note> addNote(NoteUpsert note) async {
    try {
      final data = await _client
          .from('notes')
          .insert(note.toMap())
          .select()
          .single();

      return Note.fromMap(data);
    } on PostgrestException catch (e) {
      throw Exception('Failed to add note: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error during add: $e');
    }
  }

  Future<Note> upsertNote(NoteUpsert note) async {
    try {
      final data = await _client
          .from('notes')
          .upsert(note.toMap())
          .select()
          .single();

      return Note.fromMap(data);
    } on PostgrestException catch (e) {
      throw Exception('Failed to upsert note: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error during upsert: $e');
    }
  }

  Future<Note> updateNote(Note note) async {
    final data = await _client
        .from('notes')
        .update(note.toMap())
        .eq('id', note.id) as List<dynamic>;

    return Note.fromMap(data.first as Map<String, dynamic>);
  }

  Future<void> deleteNote(String id) async {
    await _client.from('notes').delete().eq('id', id);
  }
}
