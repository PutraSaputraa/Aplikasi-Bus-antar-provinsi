import 'package:flutter/material.dart';
import 'package:transss/booking.dart';
import 'package:transss/models/busschedule.dart';
import 'package:transss/services/scheduleservice.dart';
import 'package:transss/util/local_storage.dart';

class Jadwalbis extends StatefulWidget {
  const Jadwalbis({super.key});

  @override
  State<Jadwalbis> createState() => _JadwalbisState();
}

class _JadwalbisState extends State<Jadwalbis> {
  final TextEditingController _searchController = TextEditingController();
  List<BusSchedule> _schedules = [];
  List<BusSchedule> _filteredSchedules = [];
  bool _isLoading = true;

  // Variabel untuk zona waktu
  String _selectedTimezone = 'WIB';
  final List<Map<String, dynamic>> _timezones = [
    {'code': 'WIB', 'name': 'WIB (GMT+7)', 'offset': 7},
    {'code': 'WITA', 'name': 'WITA (GMT+8)', 'offset': 8},
    {'code': 'WIT', 'name': 'WIT (GMT+9)', 'offset': 9},
    {'code': 'London', 'name': 'London (GMT+0)', 'offset': 0},
  ];

  String name = '';

  @override
  void initState() {
    super.initState();
    _fetchData();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    try {
      Map<String, String> profileData = await LocalStorage.getProfile();

      setState(() {
        name = profileData['username'] ?? '';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memuat data profile: $e')));
    }
  }

  Future<void> _fetchData() async {
    try {
      final schedules = await ScheduleService.fetchSchedules();
      setState(() {
        _schedules = schedules;
        _filteredSchedules = schedules;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memuat data: $e')));
    }
  }

  void _filterSchedules(String query) {
    final keyword = query.toLowerCase();
    setState(() {
      _filteredSchedules = _schedules.where((schedule) {
        return schedule.departureLocation.toLowerCase().contains(keyword) ||
            schedule.destination.toLowerCase().contains(keyword);
      }).toList();
    });
  }

  // Method untuk konversi waktu berdasarkan zona waktu yang dipilih
  DateTime _convertTime(DateTime originalTime) {
    // Asumsi waktu asli adalah WIB (GMT+7)
    const int originalOffset = 7;
    final selectedTimezone = _timezones.firstWhere(
      (tz) => tz['code'] == _selectedTimezone,
    );
    final int targetOffset = selectedTimezone['offset'];

    // Konversi ke UTC terlebih dahulu, lalu ke zona waktu target
    final DateTime utcTime = originalTime.subtract(
      Duration(hours: originalOffset),
    );
    final DateTime convertedTime = utcTime.add(Duration(hours: targetOffset));

    return convertedTime;
  }

  // Helper method untuk format waktu dengan zona waktu
  String _formatTimeRange(DateTime dateTime) {
    final convertedTime = _convertTime(dateTime);
    final hour = convertedTime.hour.toString().padLeft(2, '0');
    final minute = convertedTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute $_selectedTimezone';
  }

  // Helper method untuk format tanggal dengan zona waktu
  String _formatDate(DateTime dateTime) {
    final convertedTime = _convertTime(dateTime);
    final days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final dayName = days[convertedTime.weekday % 7];
    final day = convertedTime.day;
    final monthName = months[convertedTime.month - 1];
    final year = convertedTime.year;

    return '$dayName, $day $monthName $year';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 58, 165, 76),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 58, 165, 76),
        elevation: 0,
        title: const Text('Jadwal Bus', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Search Field
            TextField(
              controller: _searchController,
              onChanged: _filterSchedules,
              decoration: InputDecoration(
                hintText: 'Cari kota asal atau tujuan...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[200],
              ),
            ),
            const SizedBox(height: 16),

            // Timezone Dropdown
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey[50],
              ),
              child: Row(
                children: [
                  const Icon(Icons.access_time, color: Colors.green),
                  const SizedBox(width: 8),
                  const Text(
                    'Zona Waktu:',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedTimezone,
                        isExpanded: true,
                        icon: const Icon(
                          Icons.arrow_drop_down,
                          color: Colors.green,
                        ),
                        items: _timezones.map((timezone) {
                          return DropdownMenuItem<String>(
                            value: timezone['code'],
                            child: Text(
                              timezone['name'],
                              style: const TextStyle(fontSize: 14),
                            ),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setState(() {
                              _selectedTimezone = newValue;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Schedule List
            _isLoading
                ? const CircularProgressIndicator()
                : Expanded(
                    child: ListView.builder(
                      itemCount: _filteredSchedules.length,
                      itemBuilder: (context, index) {
                        final schedule = _filteredSchedules[index];
                        final convertedTime = _convertTime(
                          schedule.departureTime,
                        );

                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.green[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.directions_bus,
                                color: Colors.green,
                                size: 24,
                              ),
                            ),
                            title: Text(
                              '${schedule.departureLocation} → ${schedule.destination}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.schedule,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${convertedTime.hour.toString().padLeft(2, '0')}:${convertedTime.minute.toString().padLeft(2, '0')} $_selectedTimezone',
                                      style: TextStyle(
                                        color: Colors.grey[700],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.info_outline,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${schedule.busName} (${schedule.busType})',
                                      style: TextStyle(color: Colors.grey[600]),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green[100],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.arrow_forward_ios,
                                color: Colors.green,
                                size: 16,
                              ),
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => Booking(
                                    departure: schedule.departureLocation,
                                    destination: schedule.destination,
                                    date: _formatDate(schedule.departureTime),
                                    timeRange: _formatTimeRange(
                                      schedule.departureTime,
                                    ),
                                    busName: schedule.busName,
                                    busType: schedule.busType,
                                    passenger:
                                        name, // Ganti dengan nama penumpang yang sesuai
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
