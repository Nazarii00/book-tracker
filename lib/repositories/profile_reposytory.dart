import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:book_tracker/models/profile.dart';

class ProfileRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<Profile?> getProfile(String id) async {
    try {
      final data = await _client
          .from('profiles')
          .select()
          .eq('id', id)
          .single();

      return Profile.fromMap(data);
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST116') {
        return null;
      }
      rethrow;
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<void> createProfile(ProfileCreate profile) async {
    try {
      final user = Supabase.instance.client.auth.currentUser!;
      final data = await _client.from('profiles').insert({
        'id': user.id,
        'username': profile.username,
      });

      if (data.isEmpty) {
        throw Exception('Failed to create profile');
      }
    } on PostgrestException catch (e) {
      throw Exception('Supabase error: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<void> updateProfile(Profile profile) async {
    try {
      final data = await _client
          .from('profiles')
          .update(profile.toMap())
          .eq('id', profile.id);

      if (data.isEmpty) {
        throw Exception('Failed to update profile');
      }
    } on PostgrestException catch (e) {
      throw Exception('Supabase error: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

}
