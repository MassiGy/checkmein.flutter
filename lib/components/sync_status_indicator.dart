import 'package:flutter/material.dart';
import '../utils/locator.dart';
import '../services/attendance_service.dart';

class SyncStatusIndicator extends StatelessWidget {
  const SyncStatusIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final service = getIt<AttendanceService>();

    // Le composant écoute l'observable
    return StreamBuilder<int>(
      stream: service.queueLengthStream,
      initialData: 0,
      builder: (context, snapshot) {
        final count = snapshot.data ?? 0;
        final isSynced = count == 0;

        return Card(
          color: isSynced ? Colors.green[100] : Colors.orange[100],
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Icon(
                  isSynced ? Icons.check_circle : Icons.sync_problem,
                  color: isSynced ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isSynced
                        ? "Toutes les données sont synchronisées."
                        : "Attention: $count étudiant(s) en attente de synchro. Ne fermez pas l'appli !",
                    style: TextStyle(
                      color: isSynced ? Colors.green[900] : Colors.orange[900],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
