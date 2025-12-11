import 'dart:convert';
import 'package:http/http.dart' as http;

class SearchResult {
  final String displayName;
  final double lat;
  final double lon;

  SearchResult({required this.displayName, required this.lat, required this.lon});
}

class SearchService {
  // Use Nominatim (OpenStreetMap) for free search
  Future<List<SearchResult>> search(String query, {double? lat, double? lon}) async {
    final uri = Uri.parse('https://nominatim.openstreetmap.org/search?format=json&q=${Uri.encodeComponent(query)}&addressdetails=1&limit=12');
    final res = await http.get(uri, headers: {'User-Agent': 'ShiftsSchedulerApp/1.0 (your@email)'});
    if (res.statusCode != 200) return [];
    final data = json.decode(res.body) as List<dynamic>;
    final list = data.map((e) => SearchResult(displayName: e['display_name'] as String, lat: double.parse(e['lat']), lon: double.parse(e['lon']))).toList();
    if (lat != null && lon != null) {
      // sort by distance
      list.sort((a, b) {
        final da = _sqDist(lat, lon, a.lat, a.lon);
        final db = _sqDist(lat, lon, b.lat, b.lon);
        return da.compareTo(db);
      });
    }
    return list;
  }

  double _sqDist(double lat1, double lon1, double lat2, double lon2) {
    final dlat = lat1 - lat2;
    final dlon = lon1 - lon2;
    return dlat * dlat + dlon * dlon;
  }
}
