import 'package:flutter/material.dart';
import 'package:transss/tiketku.dart'; // Import halaman tiket
import 'package:transss/util/local_storage.dart';

class Booking extends StatelessWidget {
  final String departure;
  final String destination;
  final String date;
  final String timeRange;
  final String busName;
  final String busType;
  final String passenger;

  // Konstruktor untuk menerima data dari Jadwalbis
  Booking({
    super.key,
    required this.departure,
    required this.destination,
    required this.date,
    required this.timeRange,
    required this.busName,
    required this.busType,
    required this.passenger,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(
        title: const Text('Fill In Details'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Debug button - hapus ini setelah masalah teratasi
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: () async {
              await LocalStorage.debugStorage();
              final bookings = await LocalStorage.loadBookings();
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Debug Info'),
                  content: Text(
                    'Total bookings: ${bookings.length}\n\n${bookings.toString()}',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.green,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: const [
                Icon(Icons.looks_one, color: Colors.white),
                SizedBox(width: 8),
                Text('Book', style: TextStyle(color: Colors.white)),
                Spacer(),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 5),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date, style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 8),
                Text(
                  '$departure → $destination',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text('$timeRange\n$busName - $busType'),
                SizedBox(width: double.infinity),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Nama penumpang',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: ListTile(
              leading: const Icon(Icons.person),
              title: Text(passenger),
              onTap: () {
                // Navigasi ke pengisian detail penumpang
              },
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  try {
                    // Simpan booking baru
                    await LocalStorage.saveBooking(
                      departure: departure,
                      destination: destination,
                      date: date,
                      time: timeRange,
                      busName: busName,
                      busType: busType,
                      passenger: passenger,
                    );

                    // Tampilkan dialog sukses
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          title: const Text('Booking Berhasil!'),
                          content: Text(
                            'Tiket dari $departure ke $destination berhasil dipesan.\n\n'
                            'Tanggal: $date\n'
                            'Waktu: $timeRange\n'
                            'Bus: $busName ($busType)\n'
                            'Penumpang: $passenger',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                // Tutup dialog dan kembali ke jadwal
                                Navigator.of(context).pop(); // Tutup dialog
                                Navigator.of(
                                  context,
                                ).pop(); // Kembali ke jadwal
                              },
                              child: const Text('Pesan Lagi'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                // Tutup dialog dan lihat tiket
                                Navigator.of(context).pop(); // Tutup dialog
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const Tiketku(),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Lihat Tiket'),
                            ),
                          ],
                        );
                      },
                    );
                  } catch (e) {
                    // Tampilkan error jika gagal
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Gagal menyimpan booking: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.check_circle),
                label: const Text('CHECKOUT'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
