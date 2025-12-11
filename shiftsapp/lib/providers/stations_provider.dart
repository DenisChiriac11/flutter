import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/station_service.dart';
import '../models/station.dart';

final stationServiceProvider = Provider((ref) => StationService());

final stationsProvider = FutureProvider<List<Station>>((ref) async {
  final service = ref.read(stationServiceProvider);
  await service.loadStations();
  return service.getAllStations();
});

final searchStationsProvider = StateProvider<String>((ref) => '');

final filteredStationsProvider = Provider<List<Station>>((ref) {
  final stationsAsync = ref.watch(stationsProvider);
  final search = ref.watch(searchStationsProvider).toLowerCase();

  return stationsAsync.when(
    data: (stations) {
      if (search.isEmpty) return stations;
      return stations.where((station) {
        return station.name.toLowerCase().contains(search) || 
               station.county.toLowerCase().contains(search);
      }).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

final countiesProvider = Provider<List<String>>((ref) {
  final stationsAsync = ref.watch(stationsProvider);
  return stationsAsync.when(
    data: (stations) {
      return stations.map((s) => s.county).toSet().toList()..sort();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});
