import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:transss/models/busstation.dart';
import 'package:transss/services/busservice.dart';

class Lintasbis extends StatefulWidget {
  const Lintasbis({Key? key}) : super(key: key);

  @override
  State<Lintasbis> createState() => _LintasbisState();
}

class _LintasbisState extends State<Lintasbis> {
  final BusService _busService = BusService();
  List<BusStation> halteList = [];
  Set<Marker> markers = {};
  late GoogleMapController mapController;

  static const CameraPosition initialPosition = CameraPosition(
    target: LatLng(-2.5, 118.5), // Pusat Yogyakarta
    zoom: 5,
  );

  String lokasiSekarang = "Live Location";
  String lokasiTujuan = "Masukan Lokasi!";
  final TextEditingController _tujuanController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchHalteData();
  }

  @override
  void dispose() {
    _tujuanController.dispose();
    super.dispose();
  }

  Future<void> fetchHalteData() async {
    try {
      final List<BusStation> fetchedHalte = await _busService.fetchStations();
      debugPrint("✅ Data halte berhasil diambil: ${fetchedHalte.length}");

      setState(() {
        halteList = fetchedHalte;
        markers = fetchedHalte.map((halte) {
          debugPrint(
            "📍 Menambahkan marker: ${halte.name} (${halte.latitude}, ${halte.longitude})",
          );
          return Marker(
            markerId: MarkerId(halte.id),
            position: LatLng(halte.latitude, halte.longitude),
            infoWindow: InfoWindow(title: halte.name),
          );
        }).toSet();
      });
    } catch (e) {
      debugPrint('❌ Error fetching halte data: $e');
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  void _updateTujuan() {
    if (_tujuanController.text.trim().isNotEmpty) {
      setState(() {
        lokasiTujuan = _tujuanController.text.trim();
      });
      _tujuanController.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: initialPosition,
            markers: markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
          ),

          // Form input lokasi tujuan
          Positioned(
            left: 20,
            right: 20,
            top: 50,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _tujuanController,
                      decoration: const InputDecoration(
                        hintText: 'Masukkan lokasi tujuan',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 12),
                      ),
                      onSubmitted: (_) => _updateTujuan(),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.send,
                      color: Color.fromARGB(255, 58, 165, 76),
                    ),
                    onPressed: _updateTujuan,
                  ),
                ],
              ),
            ),
          ),

          // Informasi lokasi sekarang dan tujuan
          Positioned(
            left: 20,
            right: 20,
            bottom: 30,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(30),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Lokasi Sekarang
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Lokasi Sekarang",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: Color.fromARGB(255, 58, 165, 76),
                        ),
                      ),
                      Text(
                        lokasiSekarang,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),

                  // Panah tengah
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(
                      Icons.arrow_forward,
                      color: Color.fromARGB(255, 58, 165, 76),
                      size: 24,
                    ),
                  ),

                  // Lokasi Tujuan
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        "Lokasi Tujuan",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: Color.fromARGB(255, 58, 165, 76),
                        ),
                      ),
                      Text(lokasiTujuan, style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
