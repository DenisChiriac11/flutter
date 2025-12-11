import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ShiftService extends ChangeNotifier {
  static final ShiftService _instance = ShiftService._internal();
  factory ShiftService() => _instance;
  ShiftService._internal();

  late SharedPreferences _prefs;
  
  // Data structures
  List<Map<String, dynamic>> _swapRequests = [];
  Map<String, Map<int, String>> _shiftAssignments = {};
  
  // User Profile
  Map<String, String> _userProfile = {
    'name': 'Anton Robert',
    'role': 'Operator',
    'email': 'anton.robert@example.com',
    'phone': '+40 722 123 456',
    'avatarColor': '0xFF1976D2', // Blue
  };

  final List<String> officers = const [
    'Anton Robert',
    'Aliloaei G. Loredana',
    'Berjan I. Marian',
    'Gherghelas M. Robert',
    'Tudor G. Andreea',
  ];

  // --- Initialization ---

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _loadSwapRequests();
  }

  Future<void> _loadSwapRequests() async {
    final swapsString = _prefs.getString('swap_requests');
    if (swapsString != null) {
      try {
        final List<dynamic> decoded = jsonDecode(swapsString);
        _swapRequests = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
      } catch (e) {
        debugPrint('Error loading swaps: $e');
        _swapRequests = [];
      }
    }
    notifyListeners();
  }

  Future<void> _saveSwapRequests() async {
    await _prefs.setString('swap_requests', jsonEncode(_swapRequests));
    notifyListeners();
  }

  // --- Profile Management ---

  Map<String, String> get userProfile => Map.unmodifiable(_userProfile);

  void updateUserProfile(Map<String, String> newProfile) {
    _userProfile = {..._userProfile, ...newProfile};
    notifyListeners();
  }

  // --- Public API ---

  List<Map<String, dynamic>> get swapRequests => List.unmodifiable(_swapRequests);

  Future<void> addSwapRequest(Map<String, dynamic> request) async {
    final date = request['date'] as DateTime;
    final newRequest = Map<String, dynamic>.from(request);
    newRequest['date'] = date.toIso8601String(); 
    newRequest['id'] = DateTime.now().millisecondsSinceEpoch.toString(); 
    
    _swapRequests.insert(0, newRequest);
    await _saveSwapRequests();
  }

  Future<void> approveSwapRequest(String requestId) async {
    final index = _swapRequests.indexWhere((r) => r['id'] == requestId);
    if (index != -1) {
      final request = _swapRequests[index];
      
      // Update shift in schedule
      final officer = request['officer'];
      final date = DateTime.parse(request['date']);
      final targetShift = request['currentShift'];
      
      // Save to shared preferences for schedule update
      final dateKey = _formatDate(date);
      await _updateShiftInSchedule(officer, dateKey, targetShift);
      
      // Remove the request after approval
      _swapRequests.removeAt(index);
      await _saveSwapRequests();
    }
  }

  Future<void> rejectSwapRequest(String requestId) async {
    final index = _swapRequests.indexWhere((r) => r['id'] == requestId);
    if (index != -1) {
      // Remove the request after rejection
      _swapRequests.removeAt(index);
      await _saveSwapRequests();
    }
  }

  Future<void> _updateShiftInSchedule(String officer, String dateKey, String shiftCode) async {
    // This will be used to update the schedule when a swap is approved
    final shiftsString = _prefs.getString('approved_shifts') ?? '{}';
    final Map<String, dynamic> shifts = jsonDecode(shiftsString);
    
    if (!shifts.containsKey(officer)) {
      shifts[officer] = {};
    }
    shifts[officer][dateKey] = shiftCode;
    
    await _prefs.setString('approved_shifts', jsonEncode(shifts));
  }

  String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  // Get approved shifts for a specific officer
  Map<String, String> getApprovedShifts(String officer) {
    final shiftsString = _prefs.getString('approved_shifts') ?? '{}';
    final Map<String, dynamic> shifts = jsonDecode(shiftsString);
    
    if (shifts.containsKey(officer)) {
      return Map<String, String>.from(shifts[officer]);
    }
    return {};
  }
}
