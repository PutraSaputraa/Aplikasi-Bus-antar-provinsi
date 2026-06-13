import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:transss/util/local_storage.dart';

class Bayar extends StatefulWidget {
  final Map<String, String> ticketData;
  final VoidCallback onPaymentComplete;

  const Bayar({
    super.key,
    required this.ticketData,
    required this.onPaymentComplete,
  });

  @override
  State<Bayar> createState() => _BayarState();
}

class _BayarState extends State<Bayar> {
  late int _start;
  late Timer _timer;
  bool _isPaymentProcessing = false;
  bool _isPaymentComplete = false;
  double _currentSaldo = 0.0;
  final double _ticketPrice = 15000.0; // Harga tiket

  // Flutter Local Notifications instance
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    _start = 180; // 3 minutes countdown
    _startTimer();
    _loadSaldo();
    _initializeNotifications();
  }

  // Initialize local notifications untuk Android
  Future<void> _initializeNotifications() async {
    // Android initialization settings
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // Initialize the plugin hanya untuk Android
    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    // Initialize the plugin
    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permission untuk Android 13+
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();

    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
    }
  }

  // Handle notification tap
  void _onNotificationTapped(NotificationResponse notificationResponse) {
    // Handle notification tap jika diperlukan
    print('Notification tapped: ${notificationResponse.payload}');
  }

  // Show payment success notification
  Future<void> _showPaymentSuccessNotification() async {
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
          'payment_success_channel',
          'Payment Success',
          channelDescription: 'Notifikasi untuk konfirmasi pembayaran berhasil',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          color: Color.fromARGB(255, 58, 165, 76),
          playSound: true,
          enableVibration: true,
          enableLights: true,
          ledColor: Color.fromARGB(255, 58, 165, 76),
          ledOnMs: 1000,
          ledOffMs: 500,
          ticker: 'Pembayaran tiket berhasil',
        );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
    );

    await flutterLocalNotificationsPlugin.show(
      0, // notification id
      'Pembayaran Berhasil! ✅',
      'Tiket ${widget.ticketData['departure']} → ${widget.ticketData['destination']} telah berhasil dibayar. Selamat perjalanan!',
      notificationDetails,
      payload: 'payment_success',
    );
  }

  // Optional: Show payment reminder notification ketika waktu hampir habis
  Future<void> _showPaymentReminderNotification() async {
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
          'payment_reminder_channel',
          'Payment Reminder',
          channelDescription: 'Notifikasi pengingat pembayaran',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          color: Color.fromARGB(255, 255, 152, 0),
          playSound: true,
          enableVibration: true,
          ticker: 'QR Code akan segera expired',
        );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
    );

    await flutterLocalNotificationsPlugin.show(
      1, // notification id
      'Jangan Lupa Bayar Tiket! ⏰',
      'QR Code akan expired dalam 1 menit. Segera lakukan pembayaran.',
      notificationDetails,
      payload: 'payment_reminder',
    );
  }

  Future<void> _loadSaldo() async {
    double saldo = await LocalStorage.getSaldo();
    setState(() {
      _currentSaldo = saldo;
    });
  }

  // Start the countdown timer
  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_start == 0) {
        _timer.cancel();
        if (!_isPaymentComplete) {
          _showTimeoutDialog();
        }
      } else {
        setState(() {
          _start--;
        });

        // Show reminder notification ketika tersisa 1 menit (60 detik)
        if (_start == 60 && !_isPaymentComplete) {
          _showPaymentReminderNotification();
        }
      }
    });
  }

  void _showTimeoutDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('QR Code Expired'),
        content: const Text(
          'QR Code telah habis masa berlakunya. Silakan coba lagi.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop(); // Tutup dialog
              Navigator.of(context).pop(); // Kembali ke halaman tiket
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Format countdown timer as mm:ss
  String get _countdownText {
    int minutes = _start ~/ 60;
    int seconds = _start % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  // Simulasi pembayaran (seolah-olah QR code di-scan)
  void _simulatePayment() async {
    if (_isPaymentProcessing || _isPaymentComplete) return;

    // Cek apakah saldo mencukupi
    if (_currentSaldo < _ticketPrice) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saldo tidak mencukupi untuk membayar tiket!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isPaymentProcessing = true;
    });

    // Simulasi proses pembayaran
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isPaymentProcessing = false;
      _isPaymentComplete = true;
    });

    _timer.cancel();

    // Tampilkan notifikasi pembayaran berhasil
    await _showPaymentSuccessNotification();

    // Tampilkan dialog pembayaran berhasil
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Pembayaran Berhasil!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tiket Anda telah berhasil dibayar.'),
            const SizedBox(height: 12),
            Text(
              'Rute: ${widget.ticketData['departure']} → ${widget.ticketData['destination']}',
            ),
            Text('Tanggal: ${widget.ticketData['date']}'),
            Text('Waktu: ${widget.ticketData['time']}'),
            Text(
              'Bus: ${widget.ticketData['busName']} (${widget.ticketData['busType']})',
            ),
            const SizedBox(height: 12),
            Text('Harga: Rp ${_ticketPrice.toStringAsFixed(0)}'),
            Text(
              'Saldo tersisa: Rp ${(_currentSaldo - _ticketPrice).toStringAsFixed(0)}',
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop(); // Tutup dialog
              widget
                  .onPaymentComplete(); // Callback untuk hapus tiket dan kurangi saldo
              Navigator.of(context).pop(); // Kembali ke halaman tiket
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Pembayaran QRIS'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Bantuan'),
                  content: const Text(
                    'Tunjukkan QR Code ini kepada petugas untuk pembayaran tiket. '
                    'Atau tekan tombol "Simulasi Pembayaran" untuk mensimulasikan pembayaran.',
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // Info tiket
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Detail Tiket',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${widget.ticketData['departure']} → ${widget.ticketData['destination']}',
                  ),
                  Text(
                    '${widget.ticketData['date']} | ${widget.ticketData['time']}',
                  ),
                  Text(
                    '${widget.ticketData['busName']} (${widget.ticketData['busType']})',
                  ),
                  Text('Penumpang: ${widget.ticketData['passenger']}'),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Harga: Rp ${_ticketPrice.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      Text(
                        'Saldo: Rp ${_currentSaldo.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 14,
                          color: _currentSaldo >= _ticketPrice
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // QR Code container
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 58, 165, 76),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  if (_isPaymentProcessing)
                    const Column(
                      children: [
                        CircularProgressIndicator(color: Colors.white),
                        SizedBox(height: 16),
                        Text(
                          'Memproses Pembayaran...',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ],
                    )
                  else if (_isPaymentComplete)
                    const Column(
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 100,
                          color: Colors.white,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Pembayaran Berhasil!',
                          style: TextStyle(color: Colors.white, fontSize: 18),
                        ),
                      ],
                    )
                  else
                    const Icon(Icons.qr_code, size: 200, color: Colors.white),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Countdown timer and message
            if (!_isPaymentComplete) ...[
              const Text(
                'QR code hanya berlaku selama 3 menit.',
                style: TextStyle(fontSize: 14, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'QR Code berlaku selama: $_countdownText',
                style: const TextStyle(fontSize: 16, color: Colors.black87),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
            ],

            // Tombol simulasi pembayaran (untuk testing)
            if (!_isPaymentComplete && !_isPaymentProcessing)
              ElevatedButton.icon(
                onPressed: _simulatePayment,
                icon: const Icon(Icons.payment),
                label: const Text('Simulasi Pembayaran'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
