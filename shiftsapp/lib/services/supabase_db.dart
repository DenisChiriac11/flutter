import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase DB helpers for ShiftsScheduler
/// Usage:
/// final res = await SupabaseDB.upsertProfile(fullName: 'Ion Pop');
/// final res = await SupabaseDB.saveShift(userId: uid, date: DateTime(...), shiftCode: 'S1');

class SupabaseDB {
  static final _client = Supabase.instance.client;

  /// Upsert the current user's profile (id derived from auth.currentUser)
  /// Returns the response from supabase; adapt handling to your supabase client version.
  static Future<dynamic> upsertProfile({String? fullName}) async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Not authenticated');

    final row = {
      'id': user.id,
      'email': user.email,
      'full_name': fullName ?? (user.userMetadata?['full_name'] ?? '')
    };

    try {
      debugPrint('DB: Upserting profile: $row');
      // Using upsert + select to return the inserted/updated row
      final res = await _client.from('profiles').upsert(row).select();
      debugPrint('DB: Upsert response: $res');
      return res;
    } catch (e) {
      debugPrint('DB ERROR in upsertProfile: $e');
      rethrow;
    }
  }

  /// Save a single shift (upsert by user_id + shift_date)
  static Future<dynamic> saveShift({
    required String userId,
    required DateTime date,
    required String shiftCode,
  }) async {
    final dayIso = date.toIso8601String().split('T').first; // YYYY-MM-DD
    final row = {
      'user_id': userId,
      'shift_date': dayIso,
      'shift_code': shiftCode,
    };
    return await _client.from('shifts').upsert(row, onConflict: 'user_id,shift_date').select();
  }

  /// Save many shifts (batch upsert). dayToShift keys are day numbers (1..31)
  static Future<dynamic> saveShiftsBatch({
    required String userId,
    required int year,
    required int month,
    required Map<int, String> dayToShift,
  }) async {
    final rows = <Map<String, dynamic>>[];
    dayToShift.forEach((day, code) {
      try {
        final date = DateTime(year, month, day);
        rows.add({
          'user_id': userId,
          'shift_date': date.toIso8601String().split('T').first,
          'shift_code': code,
        });
      } catch (_) {}
    });

    if (rows.isEmpty) return {'status': 'noop'};
    return await _client.from('shifts').upsert(rows, onConflict: 'user_id,shift_date').select();
  }

  /// Query shifts for a user between dates (inclusive)
  static Future<dynamic> getShiftsForUserBetween({
    required String userId,
    required DateTime from,
    required DateTime to,
  }) async {
    final fromIso = from.toIso8601String().split('T').first;
    final toIso = to.toIso8601String().split('T').first;
    return await _client
        .from('shifts')
        .select()
        .eq('user_id', userId)
        .gte('shift_date', fromIso)
        .lte('shift_date', toIso)
        .order('shift_date', ascending: true);
  }

  /// Get the currently authenticated user's profile row
  /// First tries the 'profiles' table, then falls back to auth.users.user_metadata
  static Future<Map<String, dynamic>?> getMyProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Not authenticated');

    try {
      // Try to get from profiles table first
      final res = await _client.from('profiles').select().eq('id', user.id).maybeSingle();
      if (res == null) {
        debugPrint('DB: No profile found in profiles table, checking auth.users.user_metadata');
        
        // Fallback: construct profile from auth.users.user_metadata
        final metadata = user.userMetadata ?? {};
        final firstName = metadata['first_name'] as String? ?? '';
        final lastName = metadata['last_name'] as String? ?? '';
        final fullName = '$firstName $lastName'.trim();
        
        debugPrint('DB: Built profile from metadata - Name: $fullName, Email: ${user.email}');
        return {
          'id': user.id,
          'email': user.email,
          'full_name': fullName.isNotEmpty ? fullName : 'User',
        };
      }
      
      debugPrint('DB: Raw response type: ${res.runtimeType}');
      debugPrint('DB: Raw response: $res');
      
      final profile = Map<String, dynamic>.from(res);
      debugPrint('DB: Converted to Map: $profile');
      return profile;
    } catch (e) {
      debugPrint('DB ERROR in getMyProfile: $e');
      rethrow;
    }
  }
}

/*
Notes:
- Run the SQL in `sql/supabase_schema.sql` in your Supabase project's SQL editor.
- Make sure your Supabase project's allowed redirect URLs and RLS settings match your app.
- Depending on the version of `supabase_flutter`/`postgrest_dart` in your `pubspec.yaml`, you may need to call
  `.execute()` after `.select()` or adjust how you read the result. The code above uses the chain-style calls
  that return the client response; if your package requires `.execute()`, change e.g.:
    final res = await _client.from('profiles').upsert(row).select();
  to:
    final res = await _client.from('profiles').upsert(row).select().execute();

*/
