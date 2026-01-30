import 'package:flutter/material.dart';
import '../services/attendance_service.dart';
import '../utils/locator.dart';

class NfcScanScreen extends StatefulWidget {
  const NfcScanScreen({super.key});

  @override
  State<NfcScanScreen> createState() => _NfcScanScreenState();
}

class _NfcScanScreenState extends State<NfcScanScreen> {
  // Retrieve the singleton instance via Service Locator
  final AttendanceService _service = getIt<AttendanceService>();

  bool _isScanning = false;
  String _statusMessage = "Ready to scan";
  Color _statusColor = Colors.grey;

  Future<void> _startNfcScan() async {
    // Update UI to show scanning state
    setState(() {
      _isScanning = true;
      _statusMessage = "Hold card near the phone...";
      _statusColor = Colors.blue;
    });

    try {
      // Trigger the NFC scan logic defined in the service layer
      String badgeId = await _service.scanStudentBadge();

      // Handle successful scan
      if (mounted) {
        setState(() {
          _statusMessage = "✅ Success!\nBadge: $badgeId";
          _statusColor = Colors.green;
        });
        
        // Provide visual feedback
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Badge $badgeId added to upload queue"),
            backgroundColor: Colors.green,
          ),
        );

        // Close screen automatically after a short delay
        await Future.delayed(const Duration(milliseconds: 1500));
        if (mounted) {
          Navigator.pop(context);
        }
      }
    } catch (e) {
      // Handle errors (hardware unavailable, timeout, etc.)
      if (mounted) {
        setState(() {
          // Clean up the exception message for display
          _statusMessage = "Info:\n${e.toString().replaceAll('Exception: ', '')}";
          _statusColor = Colors.orange; 
        });
      }
    } finally {
      // Reset scanning state (run in finally to ensure execution)
      if (mounted) {
        setState(() {
          _isScanning = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("NFC Scan")),
      // Center, to keep the layout vertically centered when it fits.
      body: Center(
        // Wrap the content in SingleChildScrollView to allow scrolling 
        // if the device is in landscape mode or has large accessibility fonts.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Visual Indicator
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _statusColor, width: 4),
                  color: _statusColor.withOpacity(0.1),
                ),
                child: Icon(
                  Icons.nfc,
                  size: 80,
                  color: _statusColor,
                ),
              ),
              const SizedBox(height: 40),
              
              // Status Text
              Text(
                _statusMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _statusColor,
                ),
              ),
              const SizedBox(height: 50),

              // Action Button
              if (!_isScanning)
                ElevatedButton.icon(
                  onPressed: _startNfcScan,
                  icon: const Icon(Icons.wifi_tethering),
                  label: const Text("START SCAN"),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  ),
                )
              else
                const CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}