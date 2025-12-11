import 'dart:convert';
import 'dart:io';

/// Transform info.json from 90-day linear format to monthly format
/// Days 1-31 = December, Days 32-62 = January, Days 63-90 = February
void main() async {
  try {
    // Read the original info.json
    final file = File('info.json');
    final jsonString = await file.readAsString();
    final Map<String, dynamic> jsonData = json.decode(jsonString);

    // Transform the data
    final Map<String, dynamic> transformedData = {};

    jsonData.forEach((officerName, shiftsList) {
      if (shiftsList is List<dynamic>) {
        // Create monthly structure for this officer
        final monthlyShifts = {
          '2025-12': <Map<String, dynamic>>[],
          '2026-01': <Map<String, dynamic>>[],
          '2026-02': <Map<String, dynamic>>[],
        };

        // Process each shift
        for (var shiftData in shiftsList) {
          final dayIn90 = shiftData['day'] as int;
          final shift = shiftData['shift'] as int;

          // Determine which month and day
          String monthKey;
          int dayInMonth;

          if (dayIn90 <= 31) {
            // December
            monthKey = '2025-12';
            dayInMonth = dayIn90;
          } else if (dayIn90 <= 62) {
            // January
            monthKey = '2026-01';
            dayInMonth = dayIn90 - 31;
          } else {
            // February
            monthKey = '2026-02';
            dayInMonth = dayIn90 - 62;
          }

          // Add to the appropriate month
          monthlyShifts[monthKey]!.add({
            'day': dayInMonth,
            'shift': shift,
          });
        }

        transformedData[officerName] = monthlyShifts;
      }
    });

    // Write the transformed data back to info.json
    final outputFile = File('info.json');
    await outputFile.writeAsString(json.encode(transformedData));

    print('✓ Transformation complete!');
    print('info.json has been updated with monthly structure');
  } catch (e) {
    print('Error: $e');
  }
}
