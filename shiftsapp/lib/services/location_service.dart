import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LocationService with ChangeNotifier {
  Position? _current;
  StreamSubscription<Position>? _positionStream;
  bool _isActive = false;
  
  final SupabaseClient _supabase = Supabase.instance.client;

  bool get isActive => _isActive;
  Position? get current => _current;

  Future<bool> _checkPermissions() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }
    return permission == LocationPermission.always || 
           permission == LocationPermission.whileInUse;
  }

  Future<void> startLocationUpdates() async {
    if (_isActive) return;
    
    try {
      bool hasPermission = await _checkPermissions();
      if (!hasPermission) {
        debugPrint('Location permissions denied');
        return;
      }

      // Get current position first
      try {
        _current = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        notifyListeners();
        await _updateUserLocation(_current!);
      } catch (e) {
        debugPrint('Error getting current position: $e');
      }

      // Listen to position updates
      _positionStream = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10, // Update every 10 meters
        ),
      ).listen((position) async {
        _current = position;
        await _updateUserLocation(position);
        notifyListeners();
      });

      _isActive = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error starting location updates: $e');
      rethrow;
    }
  }

  Future<void> stopLocationUpdates() async {
    await _positionStream?.cancel();
    _positionStream = null;
    _isActive = false;
    notifyListeners();
  }

  Future<void> _updateUserLocation(Position position) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      await _supabase.from('user_locations').upsert({
        'user_id': userId,
        'latitude': position.latitude,
        'longitude': position.longitude,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Error updating user location: $e');
      rethrow;
    }
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    super.dispose();
  }
}
