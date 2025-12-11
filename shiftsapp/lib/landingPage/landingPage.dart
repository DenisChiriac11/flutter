// dart
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/location_service.dart';
import '../services/station_service.dart';
import '../services/maps_launcher_service.dart';
import '../services/shift_service.dart';
import '../models/station.dart';
import '../auth/login_screen.dart';
import '../scheduler/Scheduler.dart';
import '../screens/shift_swap_screen.dart';
import '../screens/stations_page.dart';
import '../widgets/custom_slider_switch.dart';

// Helper function to get minimum of two numbers
double min(double a, double b) => math.min(a, b);

// Define the different screens/views for the main content area
enum DashboardView { home, schedule, shiftSwap, stations }

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  DateTime selectedDate = DateTime(2025, 12, 1);

  List<String> officers = []; // Will be populated from JSON

  Map<String, Map<int, String>> shiftAssignments = {};

  final List<ScrollController> _scrollControllers = [];
  late ScrollInSync syncScrollers;
  
  String _selectedOfficerForDashboard = 'Anton Robert';

  DashboardView _currentView = DashboardView.home;

  Map<String, String> _profile = {
    'firstName': '',
    'lastName': '',
    'email': '',
    'role': 'Operator',
  };
  bool _isDarkTheme = true;
  bool _shareLocation = false;

  bool _isLoading = false;
  bool _isLoadingProfile = false;
  bool _isLocationLoading = false;
  String? _currentStationId;
  final LocationService _locationService = LocationService();
  final StationService _stationService = StationService();
  final SupabaseClient _supabase = Supabase.instance.client;
  String? _selectedStationId;
  
  final Color primary = const Color(0xFF007AFF); // Apple blue
  final Color softBackground = const Color(0xFFF8F8F8); // Apple light gray

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadSelectedStation();
    _loadLocationPreference();
    _loadScheduleData();
  }
  
  Future<void> _loadLocationPreference() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      setState(() => _shareLocation = false);
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final localKey = 'share_location_${user.id}';
    bool? shareLocation = prefs.getBool(localKey);

    if (shareLocation == null) {
      // Fall back to Supabase value if local cache missing
      final status = await _stationService.getLocationSharingStatus(user.id);
      shareLocation = status?['share_location'] == true;
      await prefs.setBool(localKey, shareLocation);
    }

    if (shareLocation && _selectedStationId != null) {
      await _locationService.startLocationUpdates();
    }

    if (mounted) {
      setState(() {
        _shareLocation = shareLocation!;
      });
    }
  }

  Future<void> _loadThemePreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final val = prefs.getBool('isDarkTheme');
      setState(() {
        _isDarkTheme = val ?? true;
      });
    } catch (_) {}
  }

  Future<void> _setDarkTheme(bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isDarkTheme', value);
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _isDarkTheme = value;
    });
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Dark Theme'),
                // Use a local ValueNotifier to allow dragging the knob left/right
                Builder(builder: (ctx) {
                  final local = ValueNotifier<bool>(_isDarkTheme);
                  return ValueListenableBuilder<bool>(
                    valueListenable: local,
                    builder: (context, isDarkLocal, _) {
                      return GestureDetector(
                        onTap: () async {
                          local.value = !isDarkLocal;
                          await _setDarkTheme(local.value);
                        },
                        onPanUpdate: (details) {
                          // small heuristic: drag right -> dark, drag left -> light
                          if (details.delta.dx > 0) {
                            local.value = true;
                          } else if (details.delta.dx < 0) {
                            local.value = false;
                          }
                        },
                        onPanEnd: (details) async {
                          await _setDarkTheme(local.value);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 62,
                          height: 36,
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: isDarkLocal ? Colors.black87 : Colors.grey[300],
                            boxShadow: [
                              BoxShadow(
                                color: isDarkLocal ? Colors.black54 : Colors.grey.withOpacity(0.3),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Stack(
                            children: [
                              AnimatedAlign(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeInOut,
                                alignment: isDarkLocal ? Alignment.centerRight : Alignment.centerLeft,
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: isDarkLocal ? Colors.yellow[700] : Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(isDarkLocal ? Icons.nightlight_round : Icons.wb_sunny, size: 16, color: isDarkLocal ? Colors.black : Colors.orange),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
              ],
            ),
            const SizedBox(height: 8),
            const Text('Toggle between the current dark theme and a lighter interface.'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  Future<void> _loadUserData() async {
    try {
      setState(() {
        _isLoading = true;
        _isLoadingProfile = true;
      });
      final user = Supabase.instance.client.auth.currentUser;
      Map<String, dynamic>? profileRow;

      if (user != null) {
        try {
          // Try to get profile data, but don't fail if columns don't exist
          final res = await Supabase.instance.client
              .from('profiles')
              .select()
              .eq('id', user.id)
              .maybeSingle();
          if (res is Map<String, dynamic>) profileRow = res;
        } catch (e) {
          debugPrint('Error loading profile from DB: $e');
          // ignore, fallback to metadata
        }
      }

      setState(() {
        // Get names from profile table if available, otherwise from userMetadata
        final firstName = profileRow?['first_name']?.toString() ?? 
                         user?.userMetadata?['first_name']?.toString() ?? '';
        final lastName = profileRow?['last_name']?.toString() ?? 
                        user?.userMetadata?['last_name']?.toString() ?? '';
        
        _profile = {
          'firstName': firstName,
          'lastName': lastName,
          'email': user?.email ?? '',
          'role': profileRow?['role']?.toString() ?? 'Operator',
        };
        _shareLocation = profileRow?['share_location'] == true;
        _isLoadingProfile = false;
      });
    } catch (e) {
      debugPrint('Error loading profile: $e');
      setState(() => _isLoadingProfile = false);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadScheduleData() async {
    try {
      // Load the JSON file
      final String jsonString = await rootBundle.loadString('info.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);

      // Set officers from JSON keys
      setState(() {
        officers = jsonData.keys.toList();
      });

      // Process each officer's data
      jsonData.forEach((officerName, shiftsList) {
        final Map<int, String> officerShifts = {};
        final daysInMonth = _getDaysInMonth();
        
        // Initialize all days with "LIBER" (free day)
        for (int day = 1; day <= daysInMonth; day++) {
          officerShifts[day] = 'LIBER';
        }
        
        // Convert the list of shifts to a map of day -> shift code
        if (shiftsList is List<dynamic>) {
          for (var shiftData in shiftsList) {
            final dayIn90 = shiftData['day'] as int;
            final shiftNum = shiftData['shift'] as int;
            
            // Convert 90-day period to current month's day
            final dayInMonth = _convertDayToMonthDay(dayIn90);
            
            // Only include shifts that belong to the current month
            if (dayInMonth > 0 && dayInMonth <= daysInMonth) {
              // Map shift number to shift code (0 -> S1, 1 -> S2, 2 -> S3)
              String shiftCode;
              switch (shiftNum) {
                case 0:
                  shiftCode = 'S1';
                  break;
                case 1:
                  shiftCode = 'S2';
                  break;
                case 2:
                  shiftCode = 'S3';
                  break;
                default:
                  shiftCode = 'LIBER';
              }
              
              officerShifts[dayInMonth] = shiftCode;
            }
          }
        }
        
        shiftAssignments[officerName] = officerShifts;
      });

      // Update the UI
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      debugPrint('Error loading schedule data: $e');
    }
  }

  int _getDaysInMonth() { 
    return DateTime(selectedDate.year, selectedDate.month + 1, 0).day; 
  }

  /// Convert a day from the 90-day period to the current month's day
  /// Days 1-31 = December, Days 32-62 = January, Days 63-90 = February
  int _convertDayToMonthDay(int dayIn90Days) {
    final currentMonth = selectedDate.month;
    
    // December (month 12): days 1-31 from 90-day period
    if (currentMonth == 12) {
      if (dayIn90Days >= 1 && dayIn90Days <= 31) {
        return dayIn90Days;
      }
      return -1;
    }
    
    // January (month 1): days 32-62 from 90-day period map to 1-31
    if (currentMonth == 1) {
      if (dayIn90Days >= 32 && dayIn90Days <= 62) {
        return dayIn90Days - 31;
      }
      return -1;
    }
    
    // February (month 2): days 63-90 from 90-day period map to 1-28
    if (currentMonth == 2) {
      if (dayIn90Days >= 63 && dayIn90Days <= 90) {
        return dayIn90Days - 62;
      }
      return -1;
    }
    
    return -1;
  }

  Future<void> _loadSelectedStation() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _selectedStationId = prefs.getString('selected_station_id');
      _currentStationId = _selectedStationId;
    });
  }

  void _selectStation(String? stationId) {
    setState(() {
      _selectedStationId = stationId;
      _currentStationId = stationId;
    });
    if (stationId != null) {
      SharedPreferences.getInstance().then((prefs) {
        prefs.setString('selected_station_id', stationId);
      });
    }
  }

  Future<void> _toggleLocationSharing(bool value) async {
    setState(() => _isLocationLoading = true);
    
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw Exception('Trebuie să fii autentificat pentru a partaja locația.');
      }

      if (value) {
        if (_selectedStationId == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Selectează o stație mai întâi')),
            );
          }
          return;
        }

        await _locationService.startLocationUpdates();

        // Fetch one current position to save immediately
        double? lat;
        double? lon;
        try {
          final position = await MapsLauncherService.getCurrentPosition();
          lat = position.latitude;
          lon = position.longitude;
        } catch (_) {
          // Ignore position errors; we still update share_location flag
        }

        await _stationService.updateLocationSharing(
          userId: user.id,
          shareLocation: true,
          latitude: lat,
          longitude: lon,
        );
      } else {
        await _locationService.stopLocationUpdates();
        await _stationService.updateLocationSharing(
          userId: user.id,
          shareLocation: false,
        );
      }

      // Persist per-user preference locally
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('share_location_${user.id}', value);
      
      setState(() => _shareLocation = value);
    } catch (e) {
      debugPrint('Error toggling location sharing: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Eroare la activarea localizării')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLocationLoading = false);
      }
    }
  }

  void _showTeamOverviewDialog() {
    if (_selectedStationId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a station first in your Profile')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (_) => TeamOverviewDialog(
        stationId: _selectedStationId!,
        stationService: _stationService,
        isDark: _isDarkTheme,
      ),
    );
  }

  Future<void> _logout() async {
    await Supabase.instance.client.auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _showProfileDialog() {
    final selectedStation = _selectedStationId != null 
        ? _stationService.getStationById(_selectedStationId!) 
        : null;
    
    final backgroundColor = _isDarkTheme ? Colors.grey[900] : Colors.white;
    final textColor = _isDarkTheme ? Colors.white : Colors.black87;
    final subtitleColor = _isDarkTheme ? Colors.grey[400] : Colors.grey[600];
    
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: backgroundColor,
        title: Text('Profile', style: TextStyle(color: textColor)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Nume: ${_profile['firstName']} ${_profile['lastName']}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: textColor),
              ),
              const SizedBox(height: 6),
              Text(
                'Email: ${_profile['email']}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: subtitleColor),
              ),
              const SizedBox(height: 16),
              Divider(color: subtitleColor),
              const SizedBox(height: 8),
              // Share Location Toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Share Your Location',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Allow team members to see your location',
                          style: TextStyle(
                            fontSize: 12,
                            color: subtitleColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  CustomSliderSwitch(
                    value: _shareLocation,
                    isDark: _isDarkTheme,
                    activeColor: primary,
                    onChanged: (value) async {
                      final user = Supabase.instance.client.auth.currentUser;
                      if (user != null) {
                        // Get current location if enabling
                        double? lat, lon;
                        if (value) {
                          try {
                            final position = await MapsLauncherService.getCurrentPosition();
                            lat = position.latitude;
                            lon = position.longitude;
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Could not get location: $e'),
                                  backgroundColor: Colors.orange,
                                ),
                              );
                            }
                            return;
                          }
                        }
                        
                        final success = await _stationService.updateLocationSharing(
                          userId: user.id,
                          shareLocation: value,
                          latitude: lat,
                          longitude: lon,
                        );
                        
                        if (success) {
                          setState(() {
                            _shareLocation = value;
                          });
                        } else {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Failed to update location sharing'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Divider(color: subtitleColor),
              const SizedBox(height: 8),
              Text(
                'Station:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 8),
              if (selectedStation != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selectedStation.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: textColor),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      selectedStation.county,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: subtitleColor),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _showStationSelectionDialog();
                        },
                        icon: const Icon(Icons.edit_location),
                        label: const Text('Change Station'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    Text(
                      'No station selected',
                      style: TextStyle(color: subtitleColor),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _showStationSelectionDialog();
                        },
                        icon: const Icon(Icons.location_on),
                        label: const Text('Choose Station'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Close',
              style: TextStyle(color: _isDarkTheme ? Colors.blue[300] : Colors.blue[700]),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _logout();
            },
            child: Text(
              'Logout',
              style: TextStyle(color: Colors.red[400]),
            ),
          ),
        ],
      ),
    );
  }

  void _showStationSelectionDialog() {
    showDialog(
      context: context,
      builder: (_) => StationSelectionDialog(
        stationService: _stationService,
        onStationSelected: (stationId) async {
          // Update local selection immediately so UI reacts even if Supabase update fails
          _selectStation(stationId);

          final user = Supabase.instance.client.auth.currentUser;
          if (user != null) {
            final success = await _stationService.updateUserStation(user.id, stationId);
            if (!success && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('❌ Error saving station to server. Using local selection only.')),
              );
            } else if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('✅ Station saved successfully!')),
              );
            }
          }
        },
        isDark: _isDarkTheme,
      ),
    );
  }

  void _openProfileScreen() {
    _showProfileDialog();
  }

  // --- Helper methods for dashboard cards ---
  
  Map<String, dynamic> _getUpcomingShiftInfo() {
    final today = DateTime.now();
    final officerShifts = shiftAssignments[_selectedOfficerForDashboard] ?? {};
    List<String> lines = [];
    
    // 1. Check current shift status
    String todayShift = officerShifts[today.day] ?? 'LIBER';
    bool isInShift = false;
    
    if (todayShift != 'LIBER') {
      final shiftEndTime = _getShiftEndTime(todayShift);
      final now = TimeOfDay.now();
      final nowInMinutes = now.hour * 60 + now.minute;
      final endInMinutes = shiftEndTime.hour * 60 + shiftEndTime.minute;
      
      if (nowInMinutes < endInMinutes) {
        isInShift = true;
        lines.add('NOW: In $todayShift (${_getShiftTimeRange(todayShift)})');
      } else {
        lines.add('Today: Shift ended ($todayShift ${_getShiftTimeRange(todayShift)})');
      }
    } else {
      lines.add('Today: Free day');
    }

    // 2. Next 2 days
    for (int i = 1; i <= 2; i++) {
      final nextDay = today.add(Duration(days: i));
      final shift = officerShifts[nextDay.day] ?? 'LIBER';
      final monthName = _getMonthName(nextDay.month);
      
      if (shift == 'LIBER') {
        lines.add('$monthName ${nextDay.day}: Free day');
      } else {
        lines.add('$monthName ${nextDay.day}: $shift (${_getShiftTimeRange(shift)})');
      }
    }

    return {
      'description': lines.join('\n'),
      'isInShift': isInShift,
    };
  }

  TimeOfDay _getShiftEndTime(String shiftCode) {
    switch (shiftCode) {
      case 'S1':
        return const TimeOfDay(hour: 14, minute: 0);
      case 'S2':
        return const TimeOfDay(hour: 22, minute: 0);
      case 'S3':
        return const TimeOfDay(hour: 6, minute: 0);
      default:
        return const TimeOfDay(hour: 0, minute: 0);
    }
  }

  int _getPendingChangeShiftRequests() {
    final shiftService = ShiftService();
    final requests = shiftService.swapRequests;
    return requests.where((r) => 
      r['status'] == 'Pending' && 
      r['officer'] == _selectedOfficerForDashboard
    ).length;
  }

  Widget _buildUpcomingShiftsCard() {
    final shiftInfo = _getUpcomingShiftInfo();
    final description = shiftInfo['description'] as String;
    
    return Container(
      decoration: BoxDecoration(
        color: _isDarkTheme ? null : Colors.white,
        gradient: _isDarkTheme
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xff2A2A2A), Color(0xff1A1A1A)],
              )
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xffffffff), Color(0xfffafafa)],
              ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _isDarkTheme ? Colors.black.withOpacity(0.7) : Colors.black.withOpacity(0.08),
            blurRadius: _isDarkTheme ? 18 : 8,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Upcoming Shifts',
            style: TextStyle(
              color: _isDarkTheme ? Colors.white70 : Colors.black54,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _showOfficerSelectorDropdown,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: _isDarkTheme ? Colors.grey[700]! : Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _selectedOfficerForDashboard,
                    style: TextStyle(
                      color: _isDarkTheme ? Colors.white : Colors.black87,
                      fontSize: 16,
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down,
                    color: _isDarkTheme ? Colors.grey[400] : Colors.grey[600],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            description,
            style: TextStyle(
              color: _isDarkTheme ? Colors.white38 : Colors.black45,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  String _getShiftTimeRange(String shiftCode) {
    switch (shiftCode) {
      case 'S1':
        return '06:00-14:00';
      case 'S2':
        return '14:00-22:00';
      case 'S3':
        return '22:00-06:00';
      default:
        return '';
    }
  }

  Widget _buildPendingRequestsCard() {
    final pendingCount = _getPendingChangeShiftRequests();
    final subtitle = pendingCount > 0 
        ? 'Change shifts pending approval' 
        : 'No pending requests';
    
    return _DashboardCard(
      title: 'Pending Requests',
      number: pendingCount.toString(),
      subtitle: subtitle,
      icon: Icons.edit,
      iconColor: Colors.orange,
      isDark: _isDarkTheme,
    );
  }

  void _showOfficerSelectorDropdown() {
    final officersList = officers.isNotEmpty ? officers : [
      'Anton Robert',
      'Aliloaei G. Loredana',
      'Berjan I. Marian',
      'Gherghelas M. Robert',
      'Tudor G. Andreea',
    ];
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Select Officer'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: officersList.map((officer) {
              return ListTile(
                title: Text(officer),
                selected: officer == _selectedOfficerForDashboard,
                onTap: () {
                  setState(() {
                    _selectedOfficerForDashboard = officer;
                  });
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'Ianuarie', 'Februarie', 'Martie', 'Aprilie', 'Mai', 'Iunie',
      'Iulie', 'August', 'Septembrie', 'Octombrie', 'Noiembrie', 'Decembrie'
    ];
    return months[month - 1];
  }

  // --- Logic to switch the main content view ---
  Widget _buildMainContent() {
    switch (_currentView) {
      case DashboardView.schedule:
        // Use the actual scheduler screen
        return const ShiftSchedulerScreen();
      case DashboardView.shiftSwap:
        // Use the shift swap screen with theme
        return ShiftSwapScreen(isDarkTheme: _isDarkTheme);
      case DashboardView.stations:
        return StationsPage(isDarkTheme: _isDarkTheme);
      case DashboardView.home:
        return _buildDashboardHome();
    }
  }

  // --- Dashboard Home View (Main Dashboard UI) ---
  Widget _buildDashboardHome() {
    final bool isLargeScreen = MediaQuery.of(context).size.width > 600;
    return Stack(
      children: [
        // Background (dark or light)
        Container(
          decoration: BoxDecoration(
            color: _isDarkTheme ? null : softBackground,
            gradient: _isDarkTheme
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xff1A1A1A), Color(0xff0F0F0F)],
                  )
                : null,
          ),
        ),
        // Decorative gradient circles
        Positioned(
          top: -100,
          right: -50,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  const Color(0xFF5B7CFF).withOpacity(0.1),
                  const Color(0xFF5B7CFF).withOpacity(0),
                ],
              ),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          bottom: -100,
          left: -50,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  const Color(0xFF10B981).withOpacity(0.1),
                  const Color(0xFF10B981).withOpacity(0),
                ],
              ),
              shape: BoxShape.circle,
            ),
          ),
        ),
        // Main content
        SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: isLargeScreen ? 24 : 12, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
                'Welcome, ${_profile['firstName']!.isEmpty ? 'User' : _profile['firstName']}',
            style: TextStyle(
                  fontSize: 32,
              fontWeight: FontWeight.bold,
                  color: _isDarkTheme ? Colors.white : Colors.black87,
            ),
          ),
              const SizedBox(height: 28),
              _buildUpcomingShiftsCard(),
          const SizedBox(height: 20),
              _buildPendingRequestsCard(),
              const SizedBox(height: 35),
              Text(
                    'Quick Actions', 
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: _isDarkTheme ? Colors.white : Colors.black87,
                ),
                  ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: _QuickActionBtn(
                      icon: Icons.calendar_today,
                      label: 'Open Schedule',
                      onTap: () => setState(() => _currentView = DashboardView.schedule),
                      isDark: _isDarkTheme,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: _QuickActionBtn(
                      icon: Icons.refresh,
                      label: 'Change Shift',
                      onTap: () => setState(() => _currentView = DashboardView.shiftSwap),
                      isDark: _isDarkTheme,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: _QuickActionBtn(
                      icon: Icons.account_circle,
                      label: 'View Profile',
                      onTap: _openProfileScreen,
                      isDark: _isDarkTheme,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: _QuickActionBtn(
                      icon: Icons.people,
                      label: 'Team Overview',
                      onTap: _showTeamOverviewDialog,
                      isDark: _isDarkTheme,
                    ),
                  ),
                ],
              ),
          const SizedBox(height: 20),
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: _QuickActionBtn(
                            icon: Icons.local_police,
                            label: 'Stations',
                            onTap: () => setState(() => _currentView = DashboardView.stations),
                            isDark: _isDarkTheme,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: _QuickActionBtn(
                            icon: Icons.location_on,
                            label: 'Show Map',
                            onTap: () async {
                              try {
                                // If user has a selected station, open map with that location
                                if (_selectedStationId != null) {
                                  final station = _stationService.getStationById(_selectedStationId!);
                                  if (station != null) {
                                    await MapsLauncherService.openGoogleMapsWithDestination(
                                      station.latitude,
                                      station.longitude,
                                    );
                                    return;
                                  }
                                }
                                // Otherwise, just open Google Maps
                                await MapsLauncherService.openGoogleMaps();
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Could not open Maps. Please make sure Google Maps is installed.')),
                                  );
                                }
                              }
                            },
                            isDark: _isDarkTheme,
                          ),
                        ),
                      ],
                    ),
                  ),
              const SizedBox(height: 50),
              Center(
                child: Text(
                  'ShiftsScheduler • Version 1.0', 
                  style: TextStyle(
                    color: _isDarkTheme ? Colors.white54 : Colors.black45,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isLargeScreen = MediaQuery.of(context).size.width > 600;

    if (_isLoadingProfile) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // Functions passed to sidebar to change the view state
    void setHome() => setState(() => _currentView = DashboardView.home);
    void setSchedule() => setState(() => _currentView = DashboardView.schedule);
    void setShiftSwap() => setState(() => _currentView = DashboardView.shiftSwap);
    void setStations() => setState(() => _currentView = DashboardView.stations);

    return Scaffold(
      backgroundColor: _isDarkTheme ? Colors.black : (isLargeScreen ? softBackground : Colors.white),
      appBar: AppBar(
        title: Text(
          _currentView == DashboardView.home ? 'Dashboard' : 
          _currentView == DashboardView.schedule ? 'Schedule' : 
          'Shift Swap',
        ),
        backgroundColor: primary,
        elevation: 0,
        automaticallyImplyLeading: !isLargeScreen, 
      ),
      // Mobile Drawer (Fallback)
      drawer: isLargeScreen ? null : _MobileDrawer(
        profile: _profile, 
        primary: primary, 
        softBackground: softBackground, 
        onHome: setHome,
        onSchedule: setSchedule,
        onProfile: _openProfileScreen,
        onShiftSwap: setShiftSwap,
        onStations: setStations,
        onLogout: _logout,
        onSettings: _showSettingsDialog,
        selectedStationId: _selectedStationId,
        stationService: _stationService,
        selectStation: _selectStation,
        isLocationLoading: _isLocationLoading,
        shareLocation: _shareLocation,
        toggleLocationSharing: _toggleLocationSharing,
      ),
      
      body: Row(
        children: [
          // 1. Permanent Collapsible Sidebar for large screens
          if (isLargeScreen)
            CollapsibleSidebar(
              primary: primary!,
              onHome: setHome,
              onSchedule: setSchedule,
              onProfile: _openProfileScreen,
              onShiftSwap: setShiftSwap,
              onStations: setStations,
              onSettings: _showSettingsDialog,
              currentView: _currentView,
            ),
          
          // 2. Main Content Area (displays the selected view)
          Expanded(
            child: _buildMainContent(),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------------
// COLLAPSIBLE SIDEBAR IMPLEMENTATION (Stateful for hover effect)
// ----------------------------------------------------------------------

class CollapsibleSidebar extends StatefulWidget {
  final Color primary;
  final VoidCallback onSchedule;
  final VoidCallback onProfile;
  final VoidCallback onShiftSwap;
  final VoidCallback onStations;
  final VoidCallback onHome;
  final VoidCallback onSettings;
  final DashboardView currentView;

  const CollapsibleSidebar({
    super.key,
    required this.primary,
    required this.onSchedule,
    required this.onProfile,
    required this.onShiftSwap,
    required this.onStations,
    required this.onHome,
    required this.onSettings,
    required this.currentView,
  });

  @override
  State<CollapsibleSidebar> createState() => _CollapsibleSidebarState();
}

class _CollapsibleSidebarState extends State<CollapsibleSidebar> {
  bool _isHovering = false;
  static const double collapsedWidth = 64.0;
  static const double expandedWidth = 180.0;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: _isHovering
          ? min(expandedWidth, MediaQuery.of(context).size.width * 0.22)
          : collapsedWidth,
        decoration: const BoxDecoration(
          color: Colors.black,
        ),
        child: Column(
          children: [
            // Logo/Header Area
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Center(
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: _isHovering ? 1.0 : 0.0,
                  child: Text(
                    'Shifts',
                    style: TextStyle(
                      color: widget.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const Divider(height: 1),
            
            // Navigation Items
            _SidebarItem(
              icon: Icons.dashboard,
              title: 'Dashboard',
              primaryColor: widget.primary,
              onTap: widget.onHome,
              isExpanded: _isHovering,
              isSelected: widget.currentView == DashboardView.home,
            ),
            _SidebarItem(
              icon: Icons.calendar_month,
              title: 'Schedule',
              primaryColor: widget.primary,
              onTap: widget.onSchedule,
              isExpanded: _isHovering,
              isSelected: widget.currentView == DashboardView.schedule,
            ),
            _SidebarItem(
              icon: Icons.swap_horiz,
              title: 'Change Shift',
              primaryColor: widget.primary,
              onTap: widget.onShiftSwap,
              isExpanded: _isHovering,
              isSelected: widget.currentView == DashboardView.shiftSwap,
            ),
            _SidebarItem(
              icon: Icons.local_police,
              title: 'Stations',
              primaryColor: widget.primary,
              onTap: widget.onStations,
              isExpanded: _isHovering,
              isSelected: widget.currentView == DashboardView.stations,
            ),
            const Divider(),
            _SidebarItem(
              icon: Icons.person,
              title: 'View Profile',
              primaryColor: widget.primary,
              onTap: widget.onProfile,
              isExpanded: _isHovering,
              isSelected: false, 
            ),
            _SidebarItem(
              icon: Icons.settings,
              title: 'Settings',
              primaryColor: widget.primary,
              onTap: widget.onSettings,
              isExpanded: _isHovering,
              isSelected: false,
            ),
          ],
        ),
      ),
    );
  }
}


class _SidebarItem extends StatefulWidget {
  final IconData icon;
  final String title;
  final Color primaryColor;
  final VoidCallback onTap;
  final bool isExpanded;
  final bool isSelected; 

  const _SidebarItem({
    required this.icon,
    required this.title,
    required this.primaryColor,
    required this.onTap,
    required this.isExpanded,
    required this.isSelected,
  });

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _isItemHovering = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final avail = constraints.maxWidth;
        final bool showOnlyIcon = !widget.isExpanded || avail < 80;

    return MouseRegion(
      onEnter: (_) => setState(() => _isItemHovering = true),
      onExit: (_) => setState(() => _isItemHovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
              height: 72,
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: showOnlyIcon
                  ? Center(
                      child: Builder(builder: (_) {
                        final double iconSize = min(44.0, avail * 0.85);
                        return Container(
                          width: iconSize,
                          height: iconSize,
                          decoration: BoxDecoration(
                            color: widget.isSelected ? widget.primaryColor : (_isItemHovering ? widget.primaryColor.withOpacity(0.08) : Colors.grey[850]),
                            borderRadius: BorderRadius.circular(12),
          ),
                          child: Icon(widget.icon, color: widget.isSelected ? Colors.white : Colors.white70, size: iconSize * 0.55),
                        );
                      }),
                    )
                  : Row(
            children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: widget.isSelected ? widget.primaryColor : (_isItemHovering ? widget.primaryColor.withOpacity(0.08) : Colors.grey[850]),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(widget.icon, color: widget.isSelected ? Colors.white : Colors.white70, size: 26),
              ),
                        const SizedBox(width: 12),
                Expanded(
                    child: Text(
                      widget.title,
                            style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
      },
    );
  }
}

// ----------------------------------------------------------------------
// Placeholder Screen for Shift Swap (Requires primary color)
// ----------------------------------------------------------------------

class _ShiftSwapPlaceholder extends StatelessWidget {
  final Color primary;
  const _ShiftSwapPlaceholder({required this.primary});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.swap_horiz, size: 60, color: primary),
          const SizedBox(height: 16),
          const Text(
            'Shift Swap Screen',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const Text('This is the dedicated Shift Swap interface.'),
        ],
      ),
    );
  }
}


// ----------------------------------------------------------------------
// Reusable Dashboard Widgets & Mobile Drawer
// ----------------------------------------------------------------------

class _DashboardCard extends StatelessWidget {
  final String title;
  final String number;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final bool isDark;

  const _DashboardCard({
    required this.title,
    required this.number,
    required this.subtitle,
    required this.icon,
    this.iconColor = Colors.blueAccent,
    this.isDark = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isDark ? null : Colors.white,
        gradient: isDark
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xff2A2A2A), Color(0xff1A1A1A)],
              )
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xffffffff), Color(0xfffafafa)],
              ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.7) : Colors.black.withOpacity(0.08),
            blurRadius: isDark ? 18 : 8,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: isDark ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.6),
            blurRadius: 2,
            offset: const Offset(-2, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
                Text(
                  title,
                style: TextStyle(
                  color: isDark ? Colors.white70 : Colors.black54,
                  fontSize: 16,
                ),
            ),
            const SizedBox(height: 8),
            Text(
                number,
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
                style: TextStyle(
                  color: isDark ? Colors.white38 : Colors.black45,
                  fontSize: 14,
                ),
            ),
          ],
        ),
          Icon(
            icon,
            size: 34,
            color: iconColor,
            ),
          ],
        ),
    );
  }
}

class _MobileDrawer extends StatelessWidget {
  final Map<String, String> profile;
  final Color primary;
  final Color softBackground;
  final VoidCallback onHome;
  final VoidCallback onSchedule;
  final VoidCallback onProfile;
  final VoidCallback onShiftSwap;
  final VoidCallback onStations;
  final VoidCallback onLogout;
  final VoidCallback onSettings;
  final String? selectedStationId;
  final StationService stationService;
  final Function(String?) selectStation;
  final bool isLocationLoading;
  final bool shareLocation;
  final Future<void> Function(bool) toggleLocationSharing;

  const _MobileDrawer({
    Key? key,
    required this.profile,
    required this.primary,
    required this.softBackground,
    required this.onHome,
    required this.onSchedule,
    required this.onProfile,
    required this.onShiftSwap,
    required this.onStations,
    required this.onLogout,
    required this.onSettings,
    required this.selectedStationId,
    required this.stationService,
    required this.selectStation,
    required this.isLocationLoading,
    required this.shareLocation,
    required this.toggleLocationSharing,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    void _showStationSelectionDialog() async {
      final station = await showDialog<Station>(
        context: context,
        builder: (context) => StationSelectionDialog(
          stationService: stationService,
          onStationSelected: (stationId) {
            selectStation(stationId);
          },
        ),
      );

      if (station != null && context.mounted) {
        selectStation(station.id);
      }
    }
    
    void handleTap(VoidCallback action) {
      Navigator.pop(context); 
      action();
    }
    
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
            decoration: BoxDecoration(color: primary),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                Builder(builder: (_) {
                  final fullName = '${profile['firstName'] ?? ''} ${profile['lastName'] ?? ''}'.trim();
                  final initials = fullName.isEmpty ? '' : fullName.split(' ').map((s) => s[0]).take(2).join();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: softBackground,
                        child: Text(initials, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                ),
                const SizedBox(height: 8),
                      Text(fullName.isEmpty ? 'User' : fullName, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  );
                }),
                // Role intentionally hidden per user's request
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard, color: Colors.black87),
            title: const Text('Dashboard'),
            onTap: () => handleTap(onHome),
          ),
          ListTile(
            leading: const Icon(Icons.calendar_month, color: Colors.black87),
            title: const Text('Schedule'),
            onTap: () => handleTap(onSchedule),
          ),
          ListTile(
            leading: const Icon(Icons.swap_horiz, color: Colors.black87),
            title: const Text('Change Shift'),
            onTap: () => handleTap(onShiftSwap),
          ),
          ListTile(
            leading: const Icon(Icons.local_police, color: Colors.black87),
            title: const Text('Police Stations'),
            onTap: () => handleTap(onStations),
          ),
          ListTile(
            leading: const Icon(Icons.person, color: Colors.black87),
            title: const Text('View Profile'),
            onTap: () => handleTap(onProfile),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.black87),
            title: const Text('Logout'),
            onTap: () => handleTap(onLogout),
          ),
          Divider(),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () => handleTap(onSettings),
          ),
          ListTile(
            leading: const Icon(Icons.location_on),
            title: const Text('Stație selectată'),
            subtitle: Text(selectedStationId != null 
              ? stationService.getStationById(selectedStationId!)?.name ?? 'Neselectat'
              : 'Nicio stație selectată'),
            trailing: ElevatedButton(
              onPressed: () => _showStationSelectionDialog(),
              child: const Text('Schimbă'),
            ),
          ),
          SwitchListTile(
            title: const Text('Partajare locație'),
            subtitle: isLocationLoading 
                ? const Text('Se încarcă...') 
                : Text(shareLocation ? 'Locația este partajată' : 'Locația nu este partajată'),
            value: shareLocation,
            onChanged: isLocationLoading
                ? null
                : (value) {
                    // delegăm către metoda async din LandingPage
                    toggleLocationSharing(value);
                  },
            secondary: const Icon(Icons.location_searching),
          ),
        ],
      ),
    );
  }
}

// Reusable Dashboard Components

class _QuickActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDark;

  const _QuickActionBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDark = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(
          minWidth: 120,
          maxWidth: 180,
        ),
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
        decoration: BoxDecoration(
          gradient: isDark
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xff2A2A2A), Color(0xff1A1A1A)],
                )
              : const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xffffffff), Color(0xfffafafa)],
                ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black.withOpacity(0.7) : Colors.black.withOpacity(0.06),
              blurRadius: isDark ? 16 : 8,
              offset: const Offset(0, 7),
            ),
            BoxShadow(
              color: isDark ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.6),
              blurRadius: 2,
              offset: const Offset(-2, -2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 30, color: isDark ? Colors.white70 : Colors.black87),
            const SizedBox(height: 10),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Team Overview Dialog
class TeamOverviewDialog extends StatefulWidget {
  final String stationId;
  final StationService stationService;
  final bool isDark;

  const TeamOverviewDialog({super.key, 
    required this.stationId,
    required this.stationService,
    this.isDark = true,
  });

  @override
  State<TeamOverviewDialog> createState() => _TeamOverviewDialogState();
}

class _TeamOverviewDialogState extends State<TeamOverviewDialog> {
  late Future<List<Map<String, dynamic>>> _usersFuture;

  @override
  void initState() {
    super.initState();
    _usersFuture = Future.value(const []);
    _loadTeamMembers();
  }

  Future<void> _loadTeamMembers() async {
    setState(() {
      _usersFuture = widget.stationService.getUsersFromStation(widget.stationId);
    });
  }

  Widget _buildLocationButton({
    required Map<String, dynamic> user,
    required bool isDark,
    required Color textColor,
  }) {
    final shareLocation = user['share_location'] == true;
    final latitude = user['latitude'] as num?;
    final longitude = user['longitude'] as num?;
    
    if (!shareLocation || latitude == null || longitude == null) {
      return Icon(
        Icons.location_off,
        color: isDark ? Colors.grey[600] : Colors.grey[400],
        size: 20,
      );
    }
    
    return IconButton(
      icon: Icon(
        Icons.location_on,
        color: isDark ? Colors.blue[300] : Colors.blue[600],
      ),
      onPressed: () async {
        try {
          await MapsLauncherService.openGoogleMapsWithDestination(
            latitude.toDouble(),
            longitude.toDouble(),
          );
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Could not open Maps: $e'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      },
      tooltip: 'View location on map',
    );
  }

  @override
  Widget build(BuildContext context) {
    final station = widget.stationService.getStationById(widget.stationId);
    final isDark = widget.isDark;
    final backgroundColor = isDark ? Colors.grey[900] : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final cardColor = isDark ? Colors.grey[800] : Colors.grey[50];
    final subtitleColor = isDark ? Colors.grey[400] : Colors.grey[600];
    
    return AlertDialog(
      backgroundColor: backgroundColor,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Team Overview', style: TextStyle(color: textColor)),
          if (station != null) ...[
            const SizedBox(height: 8),
            Text(
              station.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.blue[300] : Colors.blue[700],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'County: ${station.county}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: subtitleColor),
            ),
          ],
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _usersFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isDark ? Colors.blue[300]! : Colors.blue[700]!,
                  ),
                ),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Text('Error: ${snapshot.error}', style: TextStyle(color: textColor)),
              );
            }

            final users = snapshot.data ?? [];
            if (users.isEmpty) {
              return Center(
                child: Text('No users found in this section', style: TextStyle(color: subtitleColor)),
              );
            }

            return ListView.builder(
              shrinkWrap: true,
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                
                // Get first name and last name
                String firstName = user['first_name']?.toString().trim() ?? '';
                String lastName = user['last_name']?.toString().trim() ?? '';
                
                // If first_name/last_name don't exist, try to parse from full_name
                if (firstName.isEmpty && lastName.isEmpty) {
                  final fullName = user['full_name']?.toString();
                  if (fullName != null && fullName.isNotEmpty) {
                    final nameParts = fullName.trim().split(' ').where((p) => p.isNotEmpty).toList();
                    if (nameParts.isNotEmpty) {
                      firstName = nameParts.first;
                      if (nameParts.length > 1) {
                        lastName = nameParts.skip(1).join(' ');
                      }
                    }
                  }
                }
                
                final email = user['email']?.toString() ?? '';
                // Use full name if available, otherwise use email
                final displayName = '$firstName $lastName'.trim();
                final finalDisplayName = displayName.isNotEmpty ? displayName : email.split('@').first;
                
                // Generate initials from display name
                final initials = finalDisplayName.isNotEmpty 
                    ? finalDisplayName
                        .split(' ')
                        .where((s) => s.isNotEmpty)
                        .take(2)
                        .map((s) => s[0])
                        .join()
                        .toUpperCase()
                    : email.isNotEmpty 
                        ? email[0].toUpperCase()
                        : 'U';

                return Card(
                  color: cardColor,
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  elevation: isDark ? 2 : 1,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: isDark ? Colors.blue[700] : Colors.blue[300],
                      child: Text(
                        initials,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    title: Text(
                      finalDisplayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: subtitleColor),
                    ),
                    trailing: _buildLocationButton(
                      user: user,
                      isDark: isDark,
                      textColor: textColor,
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
      actions: [
        if (station != null)
          TextButton.icon(
            onPressed: () async {
              try {
                await MapsLauncherService.openGoogleMapsWithDestination(
                  station.latitude,
                  station.longitude,
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Could not open Maps')),
                );
              }
            },
            icon: Icon(Icons.map, color: isDark ? Colors.blue[300] : Colors.blue[700]),
            label: Text(
              'View on Map',
              style: TextStyle(color: isDark ? Colors.blue[300] : Colors.blue[700]),
            ),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Close', style: TextStyle(color: isDark ? Colors.blue[300] : Colors.blue[700])),
        ),
      ],
    );
  }
}

// Station Selection Dialog
class StationSelectionDialog extends StatefulWidget {
  final StationService stationService;
  final Function(String) onStationSelected;
  final bool isDark;

  const StationSelectionDialog({super.key, 
    required this.stationService,
    required this.onStationSelected,
    this.isDark = true,
  });

  @override
  State<StationSelectionDialog> createState() => _StationSelectionDialogState();
}

class _StationSelectionDialogState extends State<StationSelectionDialog> {
  late List<Station> _stations;
  String? _selectedCounty;
  late List<String> _counties;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _stations = [];
    _counties = [];
    _loadStations();
  }

  Future<void> _loadStations() async {
    setState(() => _isLoading = true);
    try {
      await widget.stationService.initialize();
      final stations = widget.stationService.getAllStations();
      final counties = widget.stationService.getAllCounties();
      setState(() {
        _stations = stations;
        _counties = counties;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading stations: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredStations = _selectedCounty == null
        ? _stations
        : _stations.where((s) => s.county.toLowerCase() == _selectedCounty!.toLowerCase()).toList();
    
    final isDark = widget.isDark;
    final backgroundColor = isDark ? Colors.grey[900] : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subtitleColor = isDark ? Colors.grey[400] : Colors.grey[600];
    final cardColor = isDark ? Colors.grey[800] : Colors.grey[50];

    return AlertDialog(
      backgroundColor: backgroundColor,
      title: Text('Choose Your Section', style: TextStyle(color: textColor)),
      content: SizedBox(
        width: double.maxFinite,
        height: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // County filter dropdown
            DropdownButtonFormField<String>(
              isExpanded: true,
              value: _selectedCounty,
              decoration: InputDecoration(
                labelText: 'Select a county',
                labelStyle: TextStyle(color: subtitleColor),
                filled: true,
                fillColor: cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: (subtitleColor ?? Colors.grey).withOpacity(0.3)),
                ),
              ),
              dropdownColor: backgroundColor,
              style: TextStyle(color: textColor),
              hint: Text('Select a county', style: TextStyle(color: subtitleColor)),
              items: [
                DropdownMenuItem(
                  value: null,
                  child: Text('All Counties', style: TextStyle(color: textColor)),
                ),
                ..._counties.map(
                  (county) => DropdownMenuItem(
                    value: county,
                    child: Text(county, style: TextStyle(color: textColor)),
                  ),
                ),
              ],
              onChanged: (val) => setState(() => _selectedCounty = val),
            ),
            const SizedBox(height: 16),
            // Stations list
            Expanded(
              child: ListView.builder(
                itemCount: filteredStations.length,
                itemBuilder: (context, index) {
                  final station = filteredStations[index];
                  return Card(
                    color: cardColor,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      title: Text(
                        station.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: textColor),
                      ),
                      subtitle: Text(
                        station.county,
                        style: TextStyle(color: subtitleColor, fontSize: 12),
                      ),
                      onTap: () {
                        if (_isLoading) return;
                        widget.onStationSelected(station.id);
                        Navigator.of(context).pop();
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: TextStyle(color: isDark ? Colors.blue[300] : Colors.blue[700]),
          ),
        ),
      ],
    );
  }
}



