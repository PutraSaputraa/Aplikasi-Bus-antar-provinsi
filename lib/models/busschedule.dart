class BusSchedule {
  final String id;
  final DateTime departureTime;
  final String busName;
  final String busType;
  final String departureLocation;
  final String destination;

  BusSchedule({
    required this.id,
    required this.departureTime,
    required this.busName,
    required this.busType,
    required this.departureLocation,
    required this.destination,
  });

  factory BusSchedule.fromJson(Map<String, dynamic> json) {
    return BusSchedule(
      id: json['id'].toString(),
      departureTime: DateTime.parse(json['departureTime']),
      busName: json['busName'],
      busType: json['busType'],
      departureLocation: json['departureLocation'],
      destination: json['destination'],
    );
  }
}
