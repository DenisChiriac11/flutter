class Station {
  final String id;
  final String name;
  final String county;
  final double latitude;
  final double longitude;

  Station({
    required this.id,
    required this.name,
    required this.county,
    required this.latitude,
    required this.longitude,
  });

  @override
  String toString() {
    return 'Station(id: $id, name: $name, county: $county)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Station && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}



