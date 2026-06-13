import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'encryption_helper.dart'; // tambahkan import ini

class LocalStorage {
  static const String _keyLogin = 'is_logged_in';
  static const String _keyUsername = 'username';
  static const String _keySaldo = 'saldo';

  // Profile data keys
  static const String _keyEmail = 'email';
  static const String _keyPhone = 'phone';
  static const String _keyGender = 'gender';

  // Booking data keys - menggunakan JSON untuk penyimpanan yang lebih reliable
  static const String _keyBookings = 'bookings_json';

  // ===================== LOGIN =====================

  static Future<void> login(String username) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLogin, true);
    await prefs.setString(_keyUsername, username);
  }

  static Future<bool> isLoggedIn() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLogin) ?? false;
  }

  static Future<String?> getUsername() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUsername);
  }

  static Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyLogin);
    await prefs.remove(_keyUsername);
    // Note: Tidak menghapus profile data saat logout
  }

  // ===================== USER & PASSWORD =====================

  // Ganti method saveUser yang lama
  // Ganti method saveUser yang lama
  static Future<void> saveUser(String username, String password) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String hashedPassword = EncryptionHelper.hashPassword(password);
    await prefs.setString('password_$username', hashedPassword);
  }

  // Ganti method checkUserPassword yang lama
  static Future<bool> checkUserPassword(
    String username,
    String password,
  ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? storedHash = prefs.getString('password_$username');

    if (storedHash == null) return false;

    return EncryptionHelper.verifyPassword(password, storedHash);
  }

  // ===================== PROFILE DATA =====================

  // Menyimpan email
  static Future<void> saveEmail(String email) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? username = await getUsername();
    if (username != null) {
      await prefs.setString('${_keyEmail}_$username', email);
    }
  }

  // Mengambil email
  static Future<String> getEmail() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? username = await getUsername();
    if (username != null) {
      return prefs.getString('${_keyEmail}_$username') ?? '';
    }
    return '';
  }

  // Menyimpan nomor telepon
  static Future<void> savePhone(String phone) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? username = await getUsername();
    if (username != null) {
      await prefs.setString('${_keyPhone}_$username', phone);
    }
  }

  // Mengambil nomor telepon
  static Future<String> getPhone() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? username = await getUsername();
    if (username != null) {
      return prefs.getString('${_keyPhone}_$username') ?? '';
    }
    return '';
  }

  // Menyimpan gender
  static Future<void> saveGender(String gender) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? username = await getUsername();
    if (username != null) {
      await prefs.setString('${_keyGender}_$username', gender);
    }
  }

  // Mengambil gender
  static Future<String> getGender() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? username = await getUsername();
    if (username != null) {
      return prefs.getString('${_keyGender}_$username') ?? '';
    }
    return '';
  }

  // Menyimpan semua profile data sekaligus
  static Future<void> saveProfile({
    required String email,
    required String phone,
    required String gender,
  }) async {
    await saveEmail(email);
    await savePhone(phone);
    await saveGender(gender);
  }

  // Mengambil semua profile data sekaligus
  static Future<Map<String, String>> getProfile() async {
    return {
      'username': await getUsername() ?? '',
      'email': await getEmail(),
      'phone': await getPhone(),
      'gender': await getGender(),
    };
  }

  // ===================== SALDO =====================

  static Future<void> saveSaldo(double saldo) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keySaldo, saldo);
  }

  static Future<double> getSaldo() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_keySaldo) ?? 10000.0;
  }

  static Future<void> updateSaldo(double newSaldo) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keySaldo, newSaldo);
  }

  // ===================== BOOKING =====================

  // Menyimpan booking baru menggunakan JSON
  static Future<void> saveBooking({
    required String departure,
    required String destination,
    required String date,
    required String time,
    required String busName,
    required String busType,
    required String passenger,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      // Debug: Print untuk melihat apa yang disimpan
      print('=== SAVING BOOKING ===');
      print('Departure: $departure');
      print('Destination: $destination');
      print('Date: $date');
      print('Time: $time');
      print('Bus: $busName - $busType');
      print('Passenger: $passenger');

      // Ambil daftar booking yang sudah ada
      String? existingData = prefs.getString(_keyBookings);
      List<Map<String, dynamic>> bookings = [];

      if (existingData != null && existingData.isNotEmpty) {
        try {
          List<dynamic> decodedData = json.decode(existingData);
          bookings = decodedData.cast<Map<String, dynamic>>();
          print('Existing bookings loaded: ${bookings.length}');
        } catch (e) {
          print('Error decoding existing bookings: $e');
          bookings = [];
        }
      } else {
        print('No existing bookings found');
      }

      // Buat booking baru
      Map<String, dynamic> newBooking = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(), // Unique ID
        'departure': departure,
        'destination': destination,
        'date': date,
        'time': time,
        'busName': busName,
        'busType': busType,
        'passenger': passenger,
        'bookingTime': DateTime.now().toIso8601String(),
      };

      // Tambahkan booking baru ke daftar
      bookings.add(newBooking);
      print('Total bookings after adding: ${bookings.length}');

      // Simpan kembali ke SharedPreferences
      String jsonData = json.encode(bookings);
      bool saved = await prefs.setString(_keyBookings, jsonData);

      print('Save result: $saved');
      print('Data saved: $jsonData');
      print('=== BOOKING SAVED ===');

      // Verifikasi penyimpanan
      String? verifyData = prefs.getString(_keyBookings);
      print('Verification - Data in storage: $verifyData');
    } catch (e) {
      print('Error saving booking: $e');
      throw Exception('Gagal menyimpan booking: $e');
    }
  }

  // Memuat daftar booking
  static Future<List<Map<String, String>>> loadBookings() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      print('=== LOADING BOOKINGS ===');

      String? jsonData = prefs.getString(_keyBookings);
      print('Raw data from storage: $jsonData');

      if (jsonData == null || jsonData.isEmpty) {
        print('No booking data found');
        return [];
      }

      List<dynamic> decodedData = json.decode(jsonData);
      List<Map<String, String>> bookingList = [];

      for (var booking in decodedData) {
        if (booking is Map<String, dynamic>) {
          bookingList.add({
            'id': booking['id']?.toString() ?? '',
            'departure': booking['departure']?.toString() ?? '',
            'destination': booking['destination']?.toString() ?? '',
            'date': booking['date']?.toString() ?? '',
            'time': booking['time']?.toString() ?? '',
            'busName': booking['busName']?.toString() ?? '',
            'busType': booking['busType']?.toString() ?? '',
            'passenger': booking['passenger']?.toString() ?? '',
            'bookingTime': booking['bookingTime']?.toString() ?? '',
          });
        }
      }

      print('Loaded ${bookingList.length} bookings');
      for (int i = 0; i < bookingList.length; i++) {
        print(
          'Booking $i: ${bookingList[i]['departure']} -> ${bookingList[i]['destination']}',
        );
      }
      print('=== BOOKINGS LOADED ===');

      return bookingList;
    } catch (e) {
      print('Error loading bookings: $e');
      return [];
    }
  }

  // Menghapus booking berdasarkan ID
  static Future<void> deleteBooking(String bookingId) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      String? jsonData = prefs.getString(_keyBookings);
      if (jsonData == null || jsonData.isEmpty) return;

      List<dynamic> decodedData = json.decode(jsonData);
      List<Map<String, dynamic>> bookings = decodedData
          .cast<Map<String, dynamic>>();

      // Hapus booking dengan ID yang sesuai
      bookings.removeWhere((booking) => booking['id'] == bookingId);

      // Simpan kembali
      String updatedJsonData = json.encode(bookings);
      await prefs.setString(_keyBookings, updatedJsonData);

      print('Booking with ID $bookingId deleted');
    } catch (e) {
      print('Error deleting booking: $e');
    }
  }

  // Menghapus semua booking
  static Future<void> clearBookings() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      bool removed = await prefs.remove(_keyBookings);
      print('All bookings cleared: $removed');
    } catch (e) {
      print('Error clearing bookings: $e');
    }
  }

  // Debug: Melihat semua keys yang tersimpan
  static Future<void> debugStorage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Set<String> keys = prefs.getKeys();
    print('=== DEBUG STORAGE ===');
    print('All keys: $keys');
    for (String key in keys) {
      print('$key: ${prefs.get(key)}');
    }
    print('=== END DEBUG ===');
  }
}
