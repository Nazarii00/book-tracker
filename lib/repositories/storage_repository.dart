import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class StorageRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<String> uploadBookCover(String userId, String filePath) async {
    final file = File(filePath);
    final bucket = 'books';
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.png';
    final filePathInBucket = '$userId/$fileName';

    await _client.storage.from(bucket).upload(
      filePathInBucket,
      file,
      fileOptions: const FileOptions(upsert: true),
    );

    return fileName;
  }

  Future<String> getBookCoverUrl(String userId, String fileName) async {
    final bucket = 'books';
    final filePath = '$userId/$fileName';
    final signedUrl = await _client.storage.from(bucket).createSignedUrl(filePath, 3600);
    return signedUrl;
  }

  Future<void> deleteBookCover(String userId, String fileName) async {
    if (fileName.isEmpty) return;

    final bucket = 'books';
    final filePath = '$userId/$fileName';

    try {
      await _client.storage.from(bucket).remove([filePath]);
    } catch (e) {
      print('Failed to delete book cover: $e');
    }
  }

}
