import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/attendance_service.dart';
import '../utils/locator.dart';
import 'student_form_screen.dart';

class NfcScanScreen extends StatefulWidget {
  const NfcScanScreen({super.key});

  @override
  State<NfcScanScreen> createState() => _NfcScanScreenState();
}

class _NfcScanScreenState extends State<NfcScanScreen> {
  // Retrieve the singleton instance via Service Locator
  final AttendanceService _service = getIt<AttendanceService>();

  bool _isScanning = false;
  String _statusMessage = "Initializing...";
  Color _statusColor = Colors.grey;

  @override
  void initState() {
    super.initState();
    // Start scanning automatically when screen opens
    _startNfcScan();
  }

  Future<void> _startNfcScan() async {
    if (!mounted) return;
    
    // Update UI to show scanning state
    setState(() {
      _isScanning = true;
      _statusMessage = "Hold card near the phone...";
      _statusColor = Colors.blue;
    });

    try {
      // 1. Hardware Scan: Get the UID only
      final String uid = await _service.scanCardUid();

      // 2. Local DB Lookup: Do we know this student?
      final Student? knownStudent = _service.getStudentByUid(uid);

      if (knownStudent != null) {
        // --- CASE A: KNOWN STUDENT ---
        _handleKnownStudent(knownStudent);
      } else {
        // --- CASE B: UNKNOWN STUDENT ---
        _handleUnknownStudent(uid);
      }

    } catch (e) {
      // Handle errors (hardware unavailable, timeout, etc.)
      if (mounted) {
        setState(() {
          _statusMessage = "Error or Cancelled";
          _statusColor = Colors.orange;
          _isScanning = false;
        });
      }
    }
  }

  void _handleKnownStudent(Student student) async {
    // Business Logic: Record the passage (Check-in/Check-out)
    _service.recordStudentPassage(student);

    // Visual Feedback
    if (mounted) {
      setState(() {
        _statusMessage = "✅ Success!\n${student.firstName} ${student.lastName}";
        _statusColor = Colors.green;
      });
    }

    // Close screen automatically after a short delay
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) Navigator.pop(context);
  }

  void _handleUnknownStudent(String uid) {
    // Redirect to Registration Form
    // We use pushReplacement to avoid going back to an empty scan screen
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => StudentFormScreen(scannedUid: uid)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("NFC Scan")),
      // Center content vertically
      body: Center(
        // SingleChildScrollView allows scrolling on small screens/landscape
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
              
              // Retry Button (Only visible if not scanning)
              if (!_isScanning) ...[
                const SizedBox(height: 30),
                ElevatedButton.icon(
                  onPressed: _startNfcScan,
                  icon: const Icon(Icons.refresh),
                  label: const Text("RETRY SCAN"),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  ),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }
}