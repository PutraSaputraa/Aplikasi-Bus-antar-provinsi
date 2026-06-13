import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:transss/models/busstation.dart';

class BusService {
  final String baseUrl =
      'https://6831c6026205ab0d6c3d912a.mockapi.io/stasiunbis';

  Future<List<BusStation>> fetchStations() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      print('📡 Status code: ${response.statusCode}');
      print('📦 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        print('📈 Jumlah data stasiun: ${data.length}');
        return data.map((json) => BusStation.fromJson(json)).toList();
      } else {
        throw Exception('Gagal mengambil data stasiun: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetchStations(): $e');
      throw Exception('Terjadi kesalahan saat fetch: $e');
    }
  }
}
