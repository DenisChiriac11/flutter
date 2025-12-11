// dart
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:collection/collection.dart';
import '../services/shift_service.dart';

// --- Helper Class for Synchronized Scrolling (Unchanged) ---
class ScrollInSync {
  final List<ScrollController> _registeredController = [];
  ScrollController? _initiator;
  bool _active = false;

  ScrollInSync(List<ScrollController> controllers) {
    for (var ctrl in controllers) {
      registerController(ctrl);
    }
  }

  void registerController(ScrollController ctrl) {
    _registeredController.add(ctrl);
  }

  void incomingNotification(ScrollNotification notif, ScrollController sender) {
    if (notif is ScrollStartNotification && !_active) {
      _initiator = sender;
      _active = true;
    }

    if (identical(sender, _initiator) && _active) {
      if (notif is ScrollUpdateNotification) {
        for (var ctrl in _registeredController) {
          if (!identical(ctrl, _initiator)) {
            ctrl.jumpTo(notif.metrics.pixels);
          }
        }
      }

      if (notif is ScrollEndNotification) {
        _initiator = null;
        _active = false;
        return;
      }
    }
  }
}

// --- Shift Data Model and Constant Definitions ---

class ShiftType {
  final String code;
  final String timeRange;
  final Color color;
  final int startHour;
  final int endHour;

  const ShiftType(this.code, this.timeRange, this.color, this.startHour, this.endHour);
}

// Predefined shifts (Must use 'const' here for constant evaluation)
final Map<String, ShiftType> shifts = const {
  'S1': ShiftType('S1', '06:00-14:00', Color(0xFFB3D9FF), 6, 14),
  'S2': ShiftType('S2', '14:00-22:00', Color(0xFFB3FFB3), 14, 22),
  'S3': ShiftType('S3', '22:00-06:00', Color(0xFFE6B3FF), 22, 6), // 6 is the next day
  'LIBER': ShiftType('LIBER', 'Zi liberă', Color(0xFFE0E0E0), -1, -1),
  'CONCEDIU': ShiftType('CONCEDIU', 'Zi de concediu', Color(0xFFFFF9B3), -1, -1),
};

// --- Main Scheduler Screen ---

class ShiftSchedulerScreen extends StatefulWidget {
  const ShiftSchedulerScreen({super.key});

  @override
  State<ShiftSchedulerScreen> createState() => _ShiftSchedulerScreenState();
}

class _ShiftSchedulerScreenState extends State<ShiftSchedulerScreen> {
  DateTime selectedDate = DateTime(2025, 12, 1); 

  List<String> officers = []; // Will be populated from JSON

  Map<String, Map<int, String>> shiftAssignments = {};

  final List<ScrollController> _scrollControllers = [];
  late ScrollInSync syncScrollers;

  @override
  void initState() {
    super.initState();
    // Initialize with empty data first
    for (int i = 0; i <= 5; ++i) {  // Use a fixed number for initial controllers
      _scrollControllers.add(ScrollController());
    }
    syncScrollers = ScrollInSync(_scrollControllers);
    
    // Then load the data asynchronously
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeSampleData().then((_) {
        // After loading data, ensure we have enough scroll controllers
        while (_scrollControllers.length <= officers.length) {
          _scrollControllers.add(ScrollController());
        }
        syncScrollers = ScrollInSync(_scrollControllers);
        if (mounted) setState(() {});
      });
    });
  }

  @override
  void dispose() {
    for (var ctrl in _scrollControllers) {
      ctrl.dispose();
    }
    super.dispose();
  }

  Future<void> _initializeSampleData() async {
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
        // Distribute 90-day period across months based on selectedDate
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

      // Apply approved shifts from ShiftService
      _applyApprovedShifts();

      // Update the UI
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      // Fallback to sample data if there's an error loading the JSON
      print('Error loading shift data: $e');
      _loadFallbackData();
    }
  }

  void _applyApprovedShifts() {
    final shiftService = ShiftService();
    
    // For each officer, apply approved shifts
    for (final officer in officers) {
      final approvedShifts = shiftService.getApprovedShifts(officer);
      
      // Apply each approved shift to the schedule
      approvedShifts.forEach((dateKey, shiftCode) {
        // Parse date key (format: YYYY-MM-DD)
        final parts = dateKey.split('-');
        if (parts.length == 3) {
          final year = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final day = int.parse(parts[2]);
          
          // Only apply if the date matches the current selected month
          if (year == selectedDate.year && month == selectedDate.month) {
            if (shiftAssignments.containsKey(officer)) {
              shiftAssignments[officer]![day] = shiftCode;
            }
          }
        }
      });
    }
  }

  void _loadFallbackData() {
    // Set the officers list with all names from the sample data
    setState(() {
      officers = [
        'Anton Robert',
        'Aliloaei G. Loredana',
        'Berjan I. Marian',
        'Gherghelas M. Robert',
        'Tudor G. Andreea',
      ];
    });

    // Fallback sample data in case JSON loading fails
    shiftAssignments['Anton Robert'] = { 2: 'S1', 4: 'S3', 5: 'S2', 6: 'S2', 7: 'S3', 9: 'S2', 10: 'S1', 11: 'S2', 12: 'S2', 13: 'S1', 15: 'S3', 17: 'S3', 18: 'S2', 19: 'S1' };
    shiftAssignments['Aliloaei G. Loredana'] = { 2: 'S3', 3: 'S1', 4: 'S2', 6: 'S2', 7: 'S3', 8: 'S2', 10: 'S1', 11: 'S2', 12: 'S3', 13: 'S1', 15: 'S2', 16: 'S2', 17: 'S3', 18: 'S2', 19: 'S1' };
    shiftAssignments['Berjan I. Marian'] = { 2: 'S2', 3: 'S2', 4: 'S1', 5: 'S3', 7: 'S2', 8: 'S1', 9: 'S3', 10: 'S2', 13: 'S3', 14: 'S2', 15: 'S1', 16: 'S2', 18: 'S2', 19: 'S3' };
    
    // Ensure we have enough scroll controllers for all officers
    while (_scrollControllers.length <= officers.length) {
      _scrollControllers.add(ScrollController());
    }
    syncScrollers = ScrollInSync(_scrollControllers);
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

  // --- Date/Time Helpers ---

  int _getDaysInMonth() { return DateTime(selectedDate.year, selectedDate.month + 1, 0).day; }
  int _getDayOfWeek(int day) { return DateTime(selectedDate.year, selectedDate.month, day).weekday; }
  String _getDayName(int weekday) {
    switch (weekday) {
      case 1: return 'Lu'; case 2: return 'Ma'; case 3: return 'Mi'; case 4: return 'Jo'; case 5: return 'Vi'; case 6: return 'Sâ'; case 7: return 'Du'; default: return '';
    }
  }
  bool _isWeekend(int day) {
    final weekday = _getDayOfWeek(day);
    return weekday == 6 || weekday == 7;
  }

  // --- Constraint Logic (No less than 8 hours rest) ---

  bool _violatesTwoShiftInARowConstraint(String officer, int day, String newShiftCode) {
    if (newShiftCode == 'LIBER' || newShiftCode == 'CONCEDIU' || newShiftCode.isEmpty) return false;

    final ShiftType? newShift = shifts[newShiftCode];
    if (newShift == null || newShift.startHour == -1) return false;

    // Check Previous Day's Shift: Did they finish work less than 8 hours ago?
    if (day > 1) {
      final prevShiftCode = shiftAssignments[officer]?[day - 1] ?? '';
      final prevShift = shifts[prevShiftCode];
      
      if (prevShift != null && prevShift.endHour != -1 && prevShift.code != 'LIBER') {
        int breakDuration;
        
        if (prevShift.code == 'S3') { 
           // S3 ends at 6 AM (06:00) on the current day
           breakDuration = newShift.startHour - 6; 
           if (breakDuration < 0) breakDuration += 24; // Handle case where new shift starts 22:00
        } else {
           // Standard case: break duration from previous shift end to new shift start
           breakDuration = newShift.startHour - prevShift.endHour;
        }

        if (breakDuration < 8) { // Minimum 8 hours rest required
          return true; 
        }
      }
    }
    return false;
  }

  // --- Build Methods ---

  @override
  Widget build(BuildContext context) {
    final daysInMonth = _getDaysInMonth();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Scheduler Schimburi'),
        centerTitle: true,
        backgroundColor: Colors.blue[700],
        automaticallyImplyLeading: false, 
      ),
      body: Column(
        children: [
          _buildMonthSelector(),
          _buildLegend(),
          const SizedBox(height: 16),
          Expanded(
            child: _buildSchedulerGrid(daysInMonth),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: DropdownButton<String>(
              value: '${_getMonthName(selectedDate.month)} ${selectedDate.year}',
              underline: const SizedBox(),
              items: _generateMonthItems(),
              onChanged: (value) {
                if (value != null) {
                  final parts = value.split(' ');
                  if (parts.length >= 2) {
                    final monthName = parts[0];
                    final year = int.tryParse(parts[1]);
                    if (year != null) {
                      final monthIndex = _getMonthIndex(monthName);
                      if (monthIndex != -1) {
                        setState(() {
                          selectedDate = DateTime(year, monthIndex + 1, 1);
                        });
                        // Reload data for the new month
                        _initializeSampleData();
                      }
                    }
                  }
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  List<DropdownMenuItem<String>> _generateMonthItems() {
    final now = DateTime.now();
    final currentYear = now.year;
    final currentMonth = now.month;
    final List<DropdownMenuItem<String>> items = [];
    
    // Generate months for current year and next 4 years
    for (int year = currentYear; year <= currentYear + 4; year++) {
      final startMonth = (year == currentYear) ? currentMonth : 1;
      for (int month = startMonth; month <= 12; month++) {
        final monthName = _getMonthName(month);
        final value = '$monthName $year';
        items.add(
          DropdownMenuItem(
            value: value,
            child: Text(value),
          ),
        );
      }
    }
    
    return items;
  }

  String _getMonthName(int month) {
    const months = [
      'Ianuarie', 'Februarie', 'Martie', 'Aprilie', 'Mai', 'Iunie',
      'Iulie', 'August', 'Septembrie', 'Octombrie', 'Noiembrie', 'Decembrie'
    ];
    return months[month - 1];
  }
  
  int _getMonthIndex(String monthName) {
    const months = [
      'Ianuarie', 'Februarie', 'Martie', 'Aprilie', 'Mai', 'Iunie',
      'Iulie', 'August', 'Septembrie', 'Octombrie', 'Noiembrie', 'Decembrie'
    ];
    return months.indexOf(monthName);
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Legenda Schimburilor:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          // First row of legends
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildLegendItem('S1', 'Schimbul 1 (06:00-14:00)', shifts['S1']!.color),
                const SizedBox(width: 8),
                _buildLegendItem('S2', 'Schimbul 2 (14:00-22:00)', shifts['S2']!.color),
                const SizedBox(width: 8),
                _buildLegendItem('S3', 'Schimbul 3 (22:00-06:00)', shifts['S3']!.color),
                const SizedBox(width: 8),
                _buildLegendItem('LIBER', 'Zi liberă', shifts['LIBER']!.color),
                const SizedBox(width: 8),
                _buildLegendItem('CONCEDIU', 'Zi de concediu', shifts['CONCEDIU']!.color),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Additional legend items
          Row(
            children: [
              Container(
                width: 16,
                height: 16,
                color: Colors.yellow[100],
              ),
              const SizedBox(width: 4),
              const Text('Weekend', style: TextStyle(fontSize: 12)),
              const SizedBox(width: 16),
              const Icon(Icons.warning, color: Colors.orange, size: 16),
              const SizedBox(width: 4),
              const Text('O singură persoană pe schimbul 2', style: TextStyle(fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String code, String description, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.grey[400]!),
      ),
      child: Text(
        '$code: $description',
        style: const TextStyle(fontSize: 12),
      ),
    );
  }

  // Main scheduler grid with unified horizontal scroll
  Widget _buildSchedulerGrid(int daysInMonth) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cellWidth = (constraints.maxWidth - 150) / 7;
        final actualCellWidth = cellWidth < 80 ? 80.0 : cellWidth;

        return SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: Column(
            children: [
              // Header with day numbers and names - unified scroll
              _buildHeader(daysInMonth, actualCellWidth, _scrollControllers[officers.length]),

              // Officer rows - unified scroll
              ...officers.mapIndexed((index, officer) => _buildOfficerRow(officer, daysInMonth, actualCellWidth, _scrollControllers[index])),
            ],
          ),
        );
      },
    );
  }

  // Header row with day numbers and day names
  Widget _buildHeader(int daysInMonth, double cellWidth, ScrollController scrollController) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[400]!)),
      ),
      child: Row(
        children: [
          // Fixed column for officer names
          Container(
            width: 150,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              border: Border(right: BorderSide(color: Colors.grey[400]!)),
            ),
            child: const Center(
              child: Text(
                'Angajat',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          // Scrollable day headers - using shared controller
          Expanded(
            child: SingleChildScrollView(
              controller: scrollController,
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(daysInMonth, (index) {
                  final day = index + 1;
                  final weekday = _getDayOfWeek(day);
                  final isWeekend = _isWeekend(day);

                  return Container(
                    width: cellWidth,
                    decoration: BoxDecoration(
                      color: isWeekend ? Colors.yellow[100] : Colors.blue[50],
                      border: Border(right: BorderSide(color: Colors.grey[300]!)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$day',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          _getDayName(weekday),
                          style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Single officer row with their shifts
  Widget _buildOfficerRow(String officer, int daysInMonth, double cellWidth, ScrollController scrollController) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Row(
        children: [
          // Fixed officer name column
          Container(
            width: 150,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(right: BorderSide(color: Colors.grey[400]!)),
            ),
            child: Text(
              officer,
              style: const TextStyle(fontSize: 13),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Scrollable shift cells
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                syncScrollers.incomingNotification(notification, scrollController);
                return false;
              },
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                controller: scrollController,
                child: Row(
                  children: List.generate(daysInMonth, (index) {
                    final day = index + 1;
                    return _buildShiftCell(officer, day, cellWidth);
                  }),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Individual shift cell
  Widget _buildShiftCell(String officer, int day, double cellWidth) {
    final shiftCode = shiftAssignments[officer]?[day] ?? '';
    final shift = shifts[shiftCode];
    final isWeekend = _isWeekend(day);

    return GestureDetector(
      onTap: () {
        _showShiftDialog(officer, day, shiftCode);
      },
      child: Container(
        width: cellWidth,
        decoration: BoxDecoration(
          color: shift?.color ?? (isWeekend ? Colors.yellow[50] : Colors.white),
          border: Border(right: BorderSide(color: Colors.grey[300]!)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (shiftCode.isNotEmpty) ...[
              Text(
                shiftCode,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              if (shiftCode != 'LIBER' && shiftCode != 'CONCEDIU')
                Text(
                  shifts[shiftCode]!.timeRange,
                  style: const TextStyle(fontSize: 9),
                ),
            ],
          ],
        ),
      ),
    );
  }

  // Dialog to show/edit shift details (with constraint check feedback)
  void _showShiftDialog(String officer, int day, String currentShift) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$officer - Ziua $day'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Schimbul actual: ${currentShift.isEmpty ? "Nealocat" : currentShift}'),
            const SizedBox(height: 16),
            const Text('Selectează schimbul:'),
            ...shifts.keys.map((key) {
              final bool violates = _violatesTwoShiftInARowConstraint(officer, day, key);

              return ListTile(
                title: Text(
                  '$key - ${shifts[key]!.timeRange}',
                  style: TextStyle(color: violates ? Colors.red : Colors.black87),
                ),
                trailing: violates
                    ? const Tooltip(
                        message: "Încalcă regula de 8 ore odihnă!",
                        child: Icon(Icons.warning, color: Colors.red),
                      )
                    : null,
                leading: Container(
                  width: 24,
                  height: 24,
                  color: shifts[key]!.color,
                ),
                enabled: !violates, // Disable if constraint is violated
                onTap: violates
                    ? null
                    : () {
                        setState(() {
                          shiftAssignments[officer] ??= {};
                          shiftAssignments[officer]![day] = key;
                        });
                        Navigator.pop(context);
                      },
              );
            }),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                shiftAssignments[officer]?.remove(day);
              });
              Navigator.pop(context);
            },
            child: const Text('Șterge'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Închide'),
          ),
        ],
      ),
    );
  }
}