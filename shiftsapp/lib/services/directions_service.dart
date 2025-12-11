import 'dart:convert';
import 'package:http/http.dart' as http;

class RouteResult {
  final List<List<double>> coords; // [[lat, lon], ...]
  final double distance; // meters
  final double duration; // seconds

  RouteResult({required this.coords, required this.distance, required this.duration});
}

class DirectionsService {
  // Use OSRM public demo server for routing with geojson
  Future<RouteResult?> getRoute(double fromLat, double fromLon, double toLat, double toLon) async {
    final uriStr = 'https://router.project-osrm.org/route/v1/driving/$fromLon,$fromLat;$toLon,$toLat?overview=full&geometries=geojson&steps=true';
    final uri = Uri.parse(uriStr);
    final res = await http.get(uri);
    if (res.statusCode != 200) return null;
    final data = json.decode(res.body) as Map<String, dynamic>;
    final routes = data['routes'] as List<dynamic>?;
    if (routes == null || routes.isEmpty) return null;
    final r = routes[0] as Map<String, dynamic>;
    final geom = r['geometry'] as Map<String, dynamic>;
    final coords = (geom['coordinates'] as List<dynamic>).map<List<double>>((c) => [(c[1] as num).toDouble(), (c[0] as num).toDouble()]).toList();
    final dist = (r['distance'] as num?)?.toDouble() ?? 0.0;
    final dur = (r['duration'] as num?)?.toDouble() ?? 0.0;
    return RouteResult(coords: coords, distance: dist, duration: dur);
  }
}
