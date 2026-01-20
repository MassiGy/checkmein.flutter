import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../utils/locator.dart';
import '../services/attendance_service.dart';
import '../models/student.dart';

class SyncStatusIndicator extends StatelessWidget {
  const SyncStatusIndicator({super.key});

  /// Generates a CSV string from the queue and triggers the system share sheet
  Future<void> _exportQueueToCsv(BuildContext context) async {
    final service = getIt<AttendanceService>();
    final List<Student> students = service.queueSnapshot;

    if (students.isEmpty) return;

    try {
      // Build CSV Content using StringBuffer for performance
      final StringBuffer csvBuffer = StringBuffer();
      // Header
      csvBuffer.writeln("Prenom,Nom,No Etudiant,No Leo,Timestamp");

      // Rows
      for (final s in students) {
        // Data Sanitization: Prevent CSV injection/breakage by removing commas
        final p = s.firstName.replaceAll(',', '');
        final n = s.lastName.replaceAll(',', '');
        final id = s.studentId;
        final leo = s.leoId;
        final time = s.entryTime?.toIso8601String() ?? "";

        csvBuffer.writeln("$p,$n,$id,$leo,$time");
      }

      // IO Operation: Write to temp storage
      final directory = await getTemporaryDirectory();
      final path = "${directory.path}/backup_attendance_${DateTime.now().millisecondsSinceEpoch}.csv";
      final File file = File(path);
      await file.writeAsString(csvBuffer.toString());

      // Trigger Native Share Sheet (Works on Mobile & Desktop)
      await Share.shareXFiles([
        XFile(path),
      ], text: 'Backup Émargement - ${students.length} étudiants');
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur d'export : $e")),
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
                // Status Row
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
                            ? "Toutes les données sont synchronisées."
                            : "Attention: $count étudiant(s) en attente.",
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

                // Export Button (Only visible if not synced)
                // If !isSynced, scatter the widgets in the given
                // array onto the scope of the parent widget, that
                // is what the ...[] syntax means
                if (!isSynced) ...[
                  const SizedBox(height: 10),
                  // SizedBox(width: double.infinity) makes the button stretch
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _exportQueueToCsv(context),
                      icon: const Icon(Icons.save_alt, color: Colors.black87),
                      label: const Text(
                        "SAUVEGARDER LE CSV DE SECOURS",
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
                      "Utilisez ce bouton si la connexion échoue pour ne pas perdre les scans.",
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