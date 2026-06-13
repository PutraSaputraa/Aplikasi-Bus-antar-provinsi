import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:transss/models/busschedule.dart';

class ScheduleService {
  static const String _baseUrl =
      'https://6831c6026205ab0d6c3d912a.mockapi.io/jadwalbis';

  static Future<List<BusSchedule>> fetchSchedules() async {
    final response = await http.get(Uri.parse(_baseUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => BusSchedule.fromJson(json)).toList();
    } else {
      throw Exception('Gagal memuat jadwal bis');
    }
  }
}
