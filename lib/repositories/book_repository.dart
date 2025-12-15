import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:book_tracker/models/book.dart';

class BookRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Book>> getUserBooks(String userId) async {
    try {
      final data = await _client
          .from('books')
          .select()
          .eq('user_id', userId) as List<dynamic>;

      return data.map((e) => Book.fromMap(e as Map<String, dynamic>)).toList();
    } on PostgrestException catch (e) {
      throw Exception('Failed to fetch books: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error while fetching books: $e');
    }
  }

  Future<Book?> getBookById(String id) async {
    try {
      final data = await _client
          .from('books')
          .select()
          .eq('id', id)
          .single() as Map<String, dynamic>?;

      if (data == null) return null;
      return Book.fromMap(data);
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST116') return null;
      throw Exception('Failed to fetch book: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error while fetching book: $e');
    }
  }

  Future<Book> updateBook(Book book) async {
    try {
      final data = await _client
          .from('books')
          .update(book.toMap())
          .eq('id', book.id)
          .select()
          .single();

      return Book.fromMap(data);
    } on PostgrestException catch (e) {
      throw Exception('Failed to update book: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error while updating book: $e');
    }
  }

  Future<Book> upsertBook(BookUpsert book) async {
    try {
      final data = await _client
          .from('books')
          .upsert(book.toMap())
          .select()
          .single();

      return Book.fromMap(data);

    } on PostgrestException catch (e) {
      throw Exception('Failed to upsert book: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error during upsert: $e');
    }
  }

  Future<void> deleteBook(String id) async {
    try {
      final data = await _client
          .from('books')
          .delete()
          .eq('id', id)
          .select();

      if ((data as List).isEmpty) {
        throw Exception('Book not deleted');
      }
    } on PostgrestException catch (e) {
      throw Exception('Failed to delete book: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error while deleting book: $e');
    }
  }
}
