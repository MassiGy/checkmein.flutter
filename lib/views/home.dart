import 'package:flutter/material.dart';
import '../utils/locator.dart';
import '../services/attendance_service.dart';
import '../components/sync_status_indicator.dart';
import 'manual_entry.dart';
import 'qr_scanner_screen.dart';
import 'nfc_scan_screen.dart'; 

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Dependency Injection: Retrieve the service singleton
  final _service = getIt<AttendanceService>();
  final TextEditingController _urlController = TextEditingController();

  /// Navigates to the QR Scanner and handles the result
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
      // LayoutBuilder to get the viewport constraints (screen height)
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Wraped the UI in a ScrollView to prevent overflow when keyboard opens
          return SingleChildScrollView(
            // constrain the box to be at least the height of the screen
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              // IntrinsicHeight is required here to let Spacers calculate 
              // the remaining vertical space within a ScrollView
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const SyncStatusIndicator(), 
                      const SizedBox(height: 20),

                      // Configuration Input
                      TextField(
                        controller: _urlController,
                        onChanged: (val) => _service.setSheetUrl(val),
                        decoration: InputDecoration(
                          labelText: "URL Script Google",
                          hintText: "https://script.google.com/...",
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.qr_code_scanner),
                            tooltip: "Scanner le QR Code de configuration",
                            onPressed: _scanQrCode,
                          ),
                        ),
                      ),


                      const Spacer(),

                      // NFC Scan Button
                      SizedBox(
                        width: 200,
                        height: 200,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            shape: const CircleBorder(),
                            backgroundColor: Colors.blueAccent,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const NfcScanScreen()),
                            );
                          },
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.nfc, size: 50, color: Colors.white),
                              Text("SCAN NFC", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
              ),
            ),
          );
        },
      ),
    );
  }
}