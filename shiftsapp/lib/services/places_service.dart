import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/place.dart';

class PlacesService {
  Future<List<Place>> loadPlaces() async {
    final raw = await rootBundle.loadString('assets/data/places.json');
    final data = json.decode(raw) as List<dynamic>;
    return data.map((e) => Place.fromJson(e as Map<String, dynamic>)).toList();
  }
}
