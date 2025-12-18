import 'package:flutter/material.dart';
import '../utils/locator.dart';
import '../models/student.dart';
import '../services/attendance_service.dart';
import '../components/sync_status_indicator.dart';
import 'manual_entry.dart';
import 'qr_scanner_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _service = getIt<AttendanceService>();
  final TextEditingController _urlController = TextEditingController();

  // simulates the NFC interaction and adds to queue
  void _simulateNfcScan() {
    if (_urlController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Configurez l'URL d'abord !")),
      );
      return;
    }

    // Create Data (Scan Time is fixed here)
    final newStudent = Student(
      firstName: "Jean",
      lastName: "Dupont",
      //studentId: "E${DateTime.now().millisecondsSinceEpoch}",
      studentId: "gm213204",
      leoId: "LEO123456",
      entryTime: DateTime.now(), // Precise Scan Time
    );

    // Add to Service Queue immediately
    _service.pushStudentQueue(newStudent);

    // Instant Visual Feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Scan enregistré : ${newStudent.firstName}"),
        backgroundColor: Colors.blue,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  // Launches the QR Scanner screen
  Future<void> _scanQrCode() async {
    // Push to the scanner page and await the result (the scanned URL)
    final String? scannedUrl = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const QrScannerScreen()),
    );

    // If a code was returned, update the controller and service
    if (scannedUrl != null && scannedUrl.isNotEmpty) {
      _service.setSheetUrl(scannedUrl);
      setState(() {
        _urlController.text = scannedUrl;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("URL configurée avec succès !")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Émargement")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const SyncStatusIndicator(), // Will update automatically based on Queue size
            const SizedBox(height: 20),

            // Configuration Input with QR Scanner Button
            TextField(
              controller: _urlController,
              onChanged: (val) => _service.setSheetUrl(val),
              decoration: InputDecoration(
                labelText: "URL Script Google",
                hintText: "https://script.google.com/...",
                border: const OutlineInputBorder(),
                // Suffix icon to trigger scanner
                suffixIcon: IconButton(
                  icon: const Icon(Icons.qr_code_scanner),
                  tooltip: "Scanner le QR Code de configuration",
                  onPressed: _scanQrCode,
                ),
              ),
            ),

            const Spacer(),

            // NFC Button
            SizedBox(
              width: 200,
              height: 200,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: const CircleBorder(),
                  backgroundColor: Colors.blueAccent,
                ),
                onPressed: _simulateNfcScan,
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.nfc, size: 50, color: Colors.white),
                    Text("SCAN", style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            ),

            const Spacer(),

            // Manual Entry Link
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ManualEntryPage()),
                );
              },
              child: const Text("Saisie Manuelle"),
            ),
          ],
        ),
      ),
    );
  }
}
