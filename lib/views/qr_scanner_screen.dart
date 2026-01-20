import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:checkmein/components/scanner_overlay.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  // Instantiate a controller to manage camera hardware (Torch/Facing)
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    returnImage: false, 
  );

  bool _hasScanned = false;

  @override
  void dispose() {
    // Ensure the hardware resources are released when the view is closed
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Configuration"),
        actions: [
          // Toggle Flashlight 
          IconButton(
            icon: const Icon(Icons.flash_on),
            tooltip: "Toggle Torch",
            onPressed: () => _controller.toggleTorch(),
          ),
          // Switch Camera (Front/Back)
          IconButton(
            icon: const Icon(Icons.cameraswitch),
            tooltip: "Switch Camera",
            onPressed: () => _controller.switchCamera(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            // Error Handling
            errorBuilder: (context, error, child) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error, color: Colors.red, size: 50),
                    const SizedBox(height: 10),
                    Text(
                      "Camera Error: ${error.errorCode}",
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              );
            },
            onDetect: (capture) {
              if (_hasScanned) return;

              for (final barcode in capture.barcodes) {
                final code = barcode.rawValue;
                // Validate URL format before accepting
                if (code != null && code.startsWith("http")) {
                  _hasScanned = true;
                  // Feedback: Audio or vibration could be added here
                  Navigator.pop(context, code);
                  break;
                }
              }
            },
          ),
          
          // Visual Overlay to guide the user
          const ScannerOverlay(),
        ],
      ),
    );
  }
}