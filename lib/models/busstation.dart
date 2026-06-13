class BusStation {
  final String id;
  final String name;
  final double latitude;
  final double longitude;

  BusStation({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  factory BusStation.fromJson(Map<String, dynamic> json) {
    return BusStation(
      id: json['id'].toString(), // ✅ FIX: konversi int ke String
      name: json['name'],
      latitude: double.parse(json['latitude'].toString()),
      longitude: double.parse(json['longitude'].toString()),
    );
  }
}
