import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/attendance_service.dart';
import '../utils/locator.dart';

class ManualEntryPage extends StatefulWidget {
  const ManualEntryPage({super.key});

  @override
  State<ManualEntryPage> createState() => _ManualEntryPageState();
}

class _ManualEntryPageState extends State<ManualEntryPage> {
  final _formKey = GlobalKey<FormState>();

  // In-view text bindings (get user input)
  final _prenomController = TextEditingController();
  final _nomController = TextEditingController();
  final _studentIdController = TextEditingController();
  final _leoIdController = TextEditingController();

  @override
  void dispose() {
    _prenomController.dispose();
    _nomController.dispose();
    _studentIdController.dispose();
    _leoIdController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // Create a student record
      // As for the NFC scan we use DateTime.now()

      // Values are not null thanks to the in-widget
      // validation logic
      final student = Student(
        firstName: _prenomController.text,
        lastName: _nomController.text,
        studentId: _studentIdController.text,
        leoId: _leoIdController.text.isNotEmpty
            ? _leoIdController.text
            : "MANUEL",
        entryTime: DateTime.now(),
      );

      // Fetch the service singleton instance to push the
      // student record to the queue.
      getIt<AttendanceService>().pushStudentQueue(student);

      // User feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Étudiant ${student.firstName} ajouté à la queue de synchro",
          ),
        ),
      );

      Navigator.pop(context); // back to previous page
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Saisie Manuelle")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Text(
                "En cas d'oubli de carte ou de nouveau arrivant, saisissez les infos ici.",
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _prenomController,
                decoration: const InputDecoration(
                  labelText: "Prénom",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Champ requis' : null,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: _nomController,
                decoration: const InputDecoration(
                  labelText: "Nom",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Champ requis' : null,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: _studentIdController,
                decoration: const InputDecoration(
                  labelText: "Numéro Étudiant",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Champ requis' : null,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: _leoIdController,
                decoration: const InputDecoration(
                  labelText: "Numéro LéoCarte (Facultatif)",
                  border: OutlineInputBorder(),
                  hintText: "Laisser vide si inconnu",
                ),
              ),
              const SizedBox(height: 30),

              ElevatedButton.icon(
                onPressed: _submitForm,
                icon: const Icon(Icons.save),
                label: const Text("Émarger l'étudiant"),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
