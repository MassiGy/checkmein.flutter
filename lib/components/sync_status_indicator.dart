import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart'; 
import '../utils/locator.dart';
import '../services/attendance_service.dart';
import '../models/student.dart';

class SyncStatusIndicator extends StatelessWidget {
  const SyncStatusIndicator({super.key});

  Future<void> _exportQueueToCsv(BuildContext context) async {
    final service = getIt<AttendanceService>();
    final List<Student> students = service.queueSnapshot;

    if (students.isEmpty) return;

    try {
      // Build CSV Content using StringBuffer for performance
      final StringBuffer csvBuffer = StringBuffer();
      
      // Header: Matches Google Sheet columns exactly
      csvBuffer.writeln("Date,N° Etudiant,N° Leo (UID),Prénom,Nom,Heure Entrée,Heure Sortie,Type");

      for (final s in students) {
        // Data Sanitization: Prevent CSV injection/breakage by removing commas
        final p = s.firstName.replaceAll(',', '');
        final n = s.lastName.replaceAll(',', '');
        final id = s.studentId;
        final leo = s.leoId;
        
        final DateTime ts = s.entryTime ?? DateTime.now();
        final String dateStr = DateFormat('dd/MM/yyyy').format(ts);
        final String timeStr = DateFormat('HH:mm:ss').format(ts);   
        
        final String type = s.scanType ?? "Inconnu"; 

        csvBuffer.writeln("$dateStr,$id,$leo,$p,$n,$timeStr,,$type");
      }

      // IO Operation: Write to temp storage
      final directory = await getTemporaryDirectory();
      final path = "${directory.path}/backup_attendance_${DateTime.now().millisecondsSinceEpoch}.csv";
      final File file = File(path);
      await file.writeAsString(csvBuffer.toString());

      // Trigger Native Share Sheet (Works on Mobile & Desktop)
      await Share.shareXFiles([
        XFile(path),
      ], text: 'Backup Attendance - ${students.length} students');
      
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Export Error: $e"))
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = getIt<AttendanceService>();

    return StreamBuilder<int>(
      stream: service.queueLengthStream,
      initialData: 0,
      builder: (context, snapshot) {
        final count = snapshot.data ?? 0;
        final isSynced = count == 0;

        return Card(
          // Semantic coloring for quick status recognition
          color: isSynced ? Colors.green[100] : Colors.orange[100],
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isSynced ? Icons.check_circle : Icons.sync_problem,
                      color: isSynced ? Colors.green : Colors.deepOrange,
                    ),
                    const SizedBox(width: 10),
                    // Expanded ensures text wraps instead of overflowing
                    Expanded(
                      child: Text(
                        isSynced
                            ? "All data synced."
                            : "Warning: $count student(s) pending.",
                        style: TextStyle(
                          color: isSynced
                              ? Colors.green[900]
                              : Colors.deepOrange[900],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                if (!isSynced) ...[
                  const SizedBox(height: 10),
                  // SizedBox(width: double.infinity) makes the button stretch
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _exportQueueToCsv(context),
                      icon: const Icon(Icons.save_alt, color: Colors.black87),
                      label: const Text(
                        "SAVE EMERGENCY CSV",
                        style: TextStyle(color: Colors.black87),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.5),
                        side: const BorderSide(color: Colors.black54),
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 4.0),
                    child: Text(
                      "Use this if connection fails to save scans manually.",
                      style: TextStyle(
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}