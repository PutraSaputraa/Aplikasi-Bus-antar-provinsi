import 'package:flutter/material.dart';
import 'package:transss/util/local_storage.dart';

class SaldoPage extends StatefulWidget {
  const SaldoPage({super.key});

  @override
  State<SaldoPage> createState() => _SaldoPageState();
}

class _SaldoPageState extends State<SaldoPage> {
  double saldo = 0.0;
  String selectedCurrency = 'IDR';

  // Kurs statis (bisa diintegrasi API untuk real-time rates)
  final Map<String, double> currencyRates = {
    'IDR': 1,
    'USD': 0.000062, // 1 IDR = 0.000062 USD
    'YEN': 0.0098, // 1 IDR = 0.0098 JPY
    'WON': 0.087, // 1 IDR = 0.087 KRW
  };

  @override
  void initState() {
    super.initState();
    loadSaldo();
  }

  Future<void> loadSaldo() async {
    double savedSaldo = await LocalStorage.getSaldo();
    setState(() {
      saldo = savedSaldo;
    });
  }

  Future<void> tambahSaldo() async {
    double newSaldo = saldo + 10000;
    await LocalStorage.saveSaldo(newSaldo);
    setState(() {
      saldo = newSaldo;
    });
  }

  String getFormattedSaldo() {
    double converted = saldo * (currencyRates[selectedCurrency] ?? 1);
    return switch (selectedCurrency) {
      'USD' => '\$${converted.toStringAsFixed(2)}',
      'YEN' => '¥${converted.toStringAsFixed(0)}',
      'WON' => '₩${converted.toStringAsFixed(0)}',
      _ => 'Rp ${converted.toStringAsFixed(0)}',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keterangan Saldo'),
        backgroundColor: const Color.fromARGB(255, 58, 165, 76),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Dropdown untuk memilih currency
            Align(
              alignment: Alignment.centerRight,
              child: DropdownButton<String>(
                value: selectedCurrency,
                items: currencyRates.keys.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedCurrency = value;
                    });
                  }
                },
              ),
            ),
            const SizedBox(height: 10),
            // Wadah saldo
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 232, 255, 232),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color.fromARGB(255, 58, 165, 76),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    'Saldo Anda',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 58, 165, 76),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    getFormattedSaldo(),
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: tambahSaldo,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Rp10.000'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 58, 165, 76),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                textStyle: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
