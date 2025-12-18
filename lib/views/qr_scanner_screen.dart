import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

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
