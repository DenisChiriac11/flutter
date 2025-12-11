import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/station.dart';
import 'romania_stations_data.dart';

class StationService {
  static final StationService _instance = StationService._internal();

  StationService._internal();

  factory StationService() {
    return _instance;
  }

  final supabase = Supabase.instance.client;
  List<Station> _allStations = [];
  bool _isLoaded = false;

  /// Load stations from Supabase (with fallback to hardcoded list)
  Future<void> loadStations() async {
    if (_isLoaded && _allStations.isNotEmpty) return;

    try {
      final response = await supabase
          .from('stations')
          .select()
          .limit(5000); // Load up to 5000 stations

      if (response.isNotEmpty) {
        _allStations = response
            .map((row) => Station(
                  id: row['id']?.toString() ?? '',
                  name: row['name'] ?? 'Unknown',
                  county: row['county'] ?? 'Unknown',
                  latitude: (row['latitude'] as num?)?.toDouble() ?? 0,
                  longitude: (row['longitude'] as num?)?.toDouble() ?? 0,
                ))
            .toList();
        _isLoaded = true;
        debugPrint('✅ Loaded ${_allStations.length} stations from Supabase');
        return;
      }
    } catch (e) {
      debugPrint('⚠️ Could not load from Supabase: $e, using fallback');
    }

    // Fallback: use hardcoded stations if DB is empty
    _allStations = getAllRomaniaPoliceStations();
    _isLoaded = true;
  }

  Future<bool> updateUserStation(String userId, String stationId) async {
    try {
      final email = supabase.auth.currentUser?.email;

      await supabase.from('profiles').upsert({
        'id': userId,
        if (email != null) 'email': email,
        'station_id': stationId,
      }, onConflict: 'id');

      debugPrint('✅ Station updated via upsert: $stationId');
      return true;
    } catch (e) {
      debugPrint('Error updating user station: $e');
      try {
        await supabase
            .from('profiles')
            .update({'station_id': stationId})
            .eq('id', userId);
        debugPrint('✅ Station updated via fallback update: $stationId');
        return true;
      } catch (updateError) {
        debugPrint('❌ Fallback update failed: $updateError');
        return false;
      }
    }
  }

  Future<List<Map<String, dynamic>>> getUsersFromSameStation(String userId) async {
    try {
      // Get the current user's station
      final userData = await supabase
          .from('profiles')
          .select('station_id')
          .eq('id', userId)
          .single();

      if (userData['station_id'] == null) return [];

      // Get all users from the same station
      final response = await supabase
          .from('profiles')
          .select('*')
          .eq('station_id', userData['station_id']);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('Error fetching station users: $e');
      return [];
    }
  }

  /// Get all available stations
  List<Station> getAllStations() => _allStations;

  /// Get a station by ID
  Station? getStationById(String id) {
    try {
      return _allStations.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Get stations by county
  List<Station> getStationsByCounty(String county) {
    return _allStations.where((s) => s.county.toLowerCase() == county.toLowerCase()).toList();
  }

  /// Initialize stations (call this before using the service)
  Future<void> initialize() async {
    await loadStations();
  }

  /// Get list of all counties
  List<String> getAllCounties() {
    final counties = <String>{};
    for (var station in _allStations) {
      counties.add(station.county);
    }
    return counties.toList()..sort();
  }

  /// Get users from a specific station (section) from Supabase
  Future<List<Map<String, dynamic>>> getUsersFromStation(String stationId) async {
    try {
      // Try to select with first_name and last_name, plus location sharing fields
      try {
        final res = await supabase
            .from('profiles')
            .select('id, first_name, last_name, email, station_id, share_location, latitude, longitude')
            .eq('station_id', stationId);
        
        return List<Map<String, dynamic>>.from(res as List);
      } catch (e) {
        // If that fails, try selecting all columns
        debugPrint('Error selecting specific columns, trying all: $e');
        final res = await supabase
            .from('profiles')
            .select()
            .eq('station_id', stationId);
        
        return List<Map<String, dynamic>>.from(res as List);
      }
    } catch (e) {
      debugPrint('Error fetching users from station: $e');
      return [];
    }
  }

  /// Update user's location sharing settings
  Future<bool> updateLocationSharing({
    required String userId,
    required bool shareLocation,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final updateData = <String, dynamic>{
        'share_location': shareLocation,
        'location_updated_at': DateTime.now().toIso8601String(),
      };
      
      if (latitude != null && longitude != null) {
        updateData['latitude'] = latitude;
        updateData['longitude'] = longitude;
      }
      
      await supabase
          .from('profiles')
          .update(updateData)
          .eq('id', userId);
      
      debugPrint('✅ Location sharing updated: $shareLocation');
      return true;
    } catch (e) {
      debugPrint('❌ Error updating location sharing: $e');
      return false;
    }
  }

  /// Get user's location sharing status
  Future<Map<String, dynamic>?> getLocationSharingStatus(String userId) async {
    try {
      final res = await supabase
          .from('profiles')
          .select('share_location, latitude, longitude, location_updated_at')
          .eq('id', userId)
          .maybeSingle();
      
      if (res != null) {
        return Map<String, dynamic>.from(res);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting location sharing status: $e');
      return null;
    }
  }

  /// Save selected station for current user
  Future<bool> setUserStation(String userId, String stationId) async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) {
        debugPrint('❌ No authenticated user');
        return false;
      }
      
      // Use upsert to handle both insert and update
      // This ensures station_id is saved even if profile doesn't exist yet
      await supabase.from('profiles').upsert({
        'id': userId,
        'email': user.email ?? '',
        'station_id': stationId,
      }, onConflict: 'id');
      
      debugPrint('✅ Station saved successfully: $stationId for user: $userId');
      return true;
    } catch (e) {
      debugPrint('❌ Error saving station to Supabase: $e');
      // Try update only as fallback
      try {
        await supabase
            .from('profiles')
            .update({'station_id': stationId})
            .eq('id', userId);
        debugPrint('✅ Station updated successfully');
        return true;
      } catch (updateError) {
        debugPrint('❌ Update also failed: $updateError');
        return false;
      }
    }
  }

  /// Get user's current station (tries DB, falls back to local storage)
  Future<String?> getUserStation(String userId) async {
    try {
      final res = await supabase
          .from('profiles')
          .select('station_id')
          .eq('id', userId)
          .maybeSingle();
      
      if (res is Map<String, dynamic> && res['station_id'] != null) {
        return res['station_id']?.toString();
      }
      return null;
    } catch (e) {
      debugPrint('Note: Could not load from Supabase: $e');
      return null;
    }
  }
}
