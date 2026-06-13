import 'package:flutter/material.dart';
import 'package:transss/bayar.dart';
import 'package:transss/util/local_storage.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class Tiketku extends StatefulWidget {
  const Tiketku({super.key});

  @override
  State<Tiketku> createState() => _TiketkuState();
}

class _TiketkuState extends State<Tiketku> {
  List<Map<String, String>> tickets = [];
  bool isLoading = true;
  late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

  @override
  void initState() {
    super.initState();
    initializeNotifications();
    loadBookings();
  }

  Future<void> initializeNotifications() async {
    tz.initializeTimeZones();
    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          'travel_reminder',
          'Travel Reminders',
          channelDescription: 'Pengingat perjalanan bus',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      platformChannelSpecifics,
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> setTravelReminder(Map<String, String> ticket, int index) async {
    try {
      // Parse tanggal dan waktu dari tiket
      String dateStr = ticket['date'] ?? '';
      String timeStr = ticket['time'] ?? '';

      if (dateStr.isNotEmpty && timeStr.isNotEmpty) {
        // Parsing format tanggal (misal: "2024-12-31")
        List<String> dateParts = dateStr.split('-');
        List<String> timeParts = timeStr.split(':');

        if (dateParts.length == 3 && timeParts.length >= 2) {
          DateTime travelDateTime = DateTime(
            int.parse(dateParts[0]), // tahun
            int.parse(dateParts[1]), // bulan
            int.parse(dateParts[2]), // hari
            int.parse(timeParts[0]), // jam
            int.parse(timeParts[1]), // menit
          );

          // Set notifikasi 1 jam sebelum keberangkatan
          DateTime reminderTime = travelDateTime.subtract(
            const Duration(hours: 1),
          );

          // Pastikan waktu reminder masih di masa depan
          if (reminderTime.isAfter(DateTime.now())) {
            await scheduleNotification(
              id: index + 1000, // ID unik untuk setiap tiket
              title: 'Pengingat Perjalanan',
              body:
                  'Perjalanan ${ticket['departure']} → ${ticket['destination']} dalam 1 jam!',
              scheduledDate: reminderTime,
            );

            // Set notifikasi tambahan 30 menit sebelum keberangkatan
            DateTime reminderTime30 = travelDateTime.subtract(
              const Duration(minutes: 30),
            );
            if (reminderTime30.isAfter(DateTime.now())) {
              await scheduleNotification(
                id: index + 2000, // ID unik untuk notifikasi kedua
                title: 'Pengingat Perjalanan - Segera!',
                body:
                    'Perjalanan ${ticket['departure']} → ${ticket['destination']} dalam 30 menit! Bersiaplah!',
                scheduledDate: reminderTime30,
              );
            }

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Pengingat berhasil diatur untuk ${ticket['departure']} → ${ticket['destination']}',
                ),
                backgroundColor: Colors.green,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Waktu perjalanan sudah lewat'),
                backgroundColor: Colors.orange,
              ),
            );
          }
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengatur pengingat: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> cancelReminder(int index) async {
    await flutterLocalNotificationsPlugin.cancel(index + 1000);
    await flutterLocalNotificationsPlugin.cancel(index + 2000);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pengingat dibatalkan'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  Future<void> loadBookings() async {
    setState(() {
      isLoading = true;
    });

    try {
      final result = await LocalStorage.loadBookings();
      setState(() {
        tickets = result;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat tiket: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void showReminderDialog(Map<String, String> ticket, int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Pengingat Perjalanan'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Atur pengingat untuk perjalanan:'),
              const SizedBox(height: 8),
              Text('${ticket['departure']} → ${ticket['destination']}'),
              Text('${ticket['date']} ${ticket['time']}'),
              const SizedBox(height: 16),
              const Text(
                'Pengingat akan dikirim:\n• 1 jam sebelum keberangkatan\n• 30 menit sebelum keberangkatan',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                setTravelReminder(ticket, index);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text(
                'Atur Pengingat',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(
        title: const Text('Tiket Saya'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadBookings,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : tickets.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.confirmation_number_outlined,
                    size: 80,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Belum ada tiket yang dipesan',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: loadBookings,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: tickets.length,
                itemBuilder: (context, index) {
                  final ticket = tickets[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.confirmation_number,
                                color: Colors.green,
                                size: 24,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Tiket #${index + 1}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              // Tombol notifikasi
                              IconButton(
                                icon: const Icon(
                                  Icons.notifications_active,
                                  color: Colors.orange,
                                ),
                                tooltip: 'Atur Pengingat',
                                onPressed: () =>
                                    showReminderDialog(ticket, index),
                              ),
                              // Tombol cancel notifikasi
                              IconButton(
                                icon: const Icon(
                                  Icons.notifications_off,
                                  color: Colors.grey,
                                ),
                                tooltip: 'Batalkan Pengingat',
                                onPressed: () => cancelReminder(index),
                              ),
                              // Tombol print
                              IconButton(
                                icon: const Icon(
                                  Icons.print,
                                  color: Colors.green,
                                ),
                                tooltip: 'Cetak Tiket',
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => Bayar(
                                        ticketData: ticket,
                                        onPaymentComplete: () async {
                                          // Callback setelah pembayaran selesai
                                          String bookingId = ticket['id'] ?? '';
                                          if (bookingId.isNotEmpty) {
                                            await LocalStorage.deleteBooking(
                                              bookingId,
                                            );

                                            // Kurangi saldo (misalnya harga tiket 15000)
                                            double currentSaldo =
                                                await LocalStorage.getSaldo();
                                            double newSaldo =
                                                currentSaldo - 15000;
                                            await LocalStorage.updateSaldo(
                                              newSaldo,
                                            );

                                            loadBookings();
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Pembayaran berhasil! Tiket telah dicetak.',
                                                ),
                                                backgroundColor: Colors.green,
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Dari',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      ticket['departure'] ?? '',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward,
                                color: Colors.green,
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    const Text(
                                      'Ke',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      ticket['destination'] ?? '',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Divider(),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.calendar_today,
                                size: 16,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                ticket['date'] ?? '',
                                style: const TextStyle(fontSize: 14),
                              ),
                              const SizedBox(width: 16),
                              const Icon(
                                Icons.access_time,
                                size: 16,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                ticket['time'] ?? '',
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.directions_bus,
                                size: 16,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${ticket['busName']} - ${ticket['busType']}',
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.person,
                                size: 16,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                ticket['passenger'] ?? '',
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
