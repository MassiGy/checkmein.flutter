import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart'; // REQUIRES: mobile_scanner package in pubspec.yaml
import '../utils/locator.dart';
import '../models/student.dart';
import '../services/attendance_service.dart';
import '../components/sync_status_indicator.dart';
import 'manual_entry.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _service = getIt<AttendanceService>();
  final TextEditingController _urlController = TextEditingController();

  // ONLY simulates the NFC interaction and adds to queue
  void _simulateNfcScan() {
    if (_urlController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Configurez l'URL d'abord !")),
      );
      return;
    }

    // 1. Create Data (Scan Time is fixed here)
    final newStudent = Student(
      firstName: "Jean",
      lastName: "Dupont",
      //studentId: "E${DateTime.now().millisecondsSinceEpoch}",
      studentId: "gm213204",
      leoId: "LEO123456",
      entryTime: DateTime.now(), // Precise Scan Time
    );

    // 2. Add to Service Queue immediately
    _service.pushStudentQueue(newStudent);

    // 3. Instant Visual Feedback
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
      appBar: AppBar(title: const Text("Émargement Batch")),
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
                // ADDED: Suffix icon to trigger scanner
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

/// A simple screen that shows the camera and returns the scanned code
class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  // Flag to prevent multiple pops if the scanner detects the same code rapidly
  bool _hasScanned = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scanner le QR Code")),
      // MobileScanner handles permission requests automatically
      body: MobileScanner(
        onDetect: (capture) {
          if (_hasScanned) return;

          final List<Barcode> barcodes = capture.barcodes;
          for (final barcode in barcodes) {
            if (barcode.rawValue != null) {
              final code = barcode.rawValue!;
              // Basic validation: ensure it looks like a URL
              if (code.startsWith("http")) {
                _hasScanned = true;
                Navigator.pop(context, code);
                break;
              }
            }
          }
        },
      ),
    );
  }
}
