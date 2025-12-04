import 'package:flutter/material.dart';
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
      studentId: "E${DateTime.now().millisecondsSinceEpoch}",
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

  void _scanQrCodeConfiguration() {
    // Update this URL to your deployed web app URL
    const simulatedUrl =
        "https://script.google.com/macros/s/AKfycbzBaGKZQoCTg4H3zRsebK-NKUDzhZfNKNLM9EPPvFOc-gK98D-CjuJxApFjnmpoztQ2/exec";
    _service.setSheetUrl(simulatedUrl);

    setState(() {
      _urlController.text = simulatedUrl;
    });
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

            // Configuration Input
            TextField(
              controller: _urlController,
              onChanged: (val) => _service.setSheetUrl(val),
              decoration: const InputDecoration(
                labelText: "URL Script Google",
                border: OutlineInputBorder(),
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
