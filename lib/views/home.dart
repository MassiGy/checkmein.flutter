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

  // Simulation du scan NFC [cite: 16]
  void _simulateNfcScan() {
    // Dans la vraie vie, ceci serait déclenché par le plugin NFC
    // final tag = await NfcManager.instance.tagSession...

    final newStudent = Student(
      firstName: "Jean",
      lastName: "Dupont",
      studentId:
          "E${DateTime.now().millisecondsSinceEpoch}", // ID bidon pour test
      leoId: "LEO123456",
      entryTime: DateTime.now(), // [cite: 9] Stockage heure d'arrivée
      // exitTime sera null pour l'instant
    );

    // [cite: 16] Utilisation de push_student_queue pour mettre à jour l'état
    _service.pushStudentQueue(newStudent);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Étudiant ${newStudent.firstName} émargé (mis en queue)"),
      ),
    );
  }

  // Simulation du scan QR Code pour configurer le sheet [cite: 5]
  void _scanQrCodeConfiguration() {
    // Simulation d'un lien obtenu par QR Code
    const simulatedUrl = "https://script.google.com/macros/s/xxxx/exec";
    _service.setSheetUrl(simulatedUrl);

    setState(() {
      _urlController.text = simulatedUrl;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Configuration Google Sheet chargée via QR !"),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Émargement Examen")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Indicateur visuel d'état (Sync) [cite: 15]
            const SyncStatusIndicator(),

            const SizedBox(height: 20),
            const Divider(),
            const Text(
              "Configuration",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            // Section Configuration (QR Code OU Saisie Manuelle)
            const SizedBox(width: 0, height: 15),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _urlController,
                    // 1. On autorise l'écriture
                    readOnly: false,
                    keyboardType:
                        TextInputType.url, // Clavier optimisé pour URL
                    // 2. On met à jour le service dès que le prof tape au clavier
                    onChanged: (value) {
                      _service.setSheetUrl(value);
                    },

                    decoration: InputDecoration(
                      labelText: "Lien API Google Sheet",
                      hintText: "https://script.google.com/...",
                      border: const OutlineInputBorder(),
                      // Petit bouton croix pour effacer facilement
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _urlController.clear();
                          _service.setSheetUrl(
                            "",
                          ); // On vide aussi dans le service
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Le bouton Scan reste là en option rapide
                FloatingActionButton.small(
                  onPressed: _scanQrCodeConfiguration,
                  tooltip: "Scanner le QR de configuration",
                  child: const Icon(Icons.qr_code_scanner),
                ),
              ],
            ),

            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),

            const Text(
              "Émargement",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            // Gros bouton d'émargement (Scan NFC)
            Expanded(
              child: Center(
                child: SizedBox(
                  width: 200,
                  height: 200,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: const CircleBorder(),
                      backgroundColor: Colors.blueAccent,
                    ),
                    onPressed: _urlController.text.isNotEmpty
                        ? _simulateNfcScan
                        : null, // Désactivé si pas configuré
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.nfc, size: 50, color: Colors.white),
                        SizedBox(height: 10),
                        Text(
                          "SCANNER CARTE\nÉTUDIANT",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            const SizedBox(height: 10),
            const Divider(),
            const SizedBox(height: 10),

            TextButton.icon(
              onPressed: () {
                // Navigation vers le formulaire
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ManualEntryPage(),
                  ),
                );
              },
              icon: const Icon(Icons.edit_note),
              label: const Text("Pas de carte ? Saisie manuelle"),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  vertical: 15,
                  horizontal: 20,
                ),
                textStyle: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
