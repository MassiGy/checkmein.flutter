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

  // Text Controllers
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
      
      // Generate unique ID if not provided
      final String fallbackId = "MANUEL_${DateTime.now().millisecondsSinceEpoch}";

      final student = Student(
        firstName: _prenomController.text,
        lastName: _nomController.text,
        studentId: _studentIdController.text,
        leoId: _leoIdController.text.isNotEmpty
            ? _leoIdController.text
            : fallbackId,
        entryTime: DateTime.now(),
        scanType: "Oubli (Saisie Manuelle)", // Explicit type for stats
      );

      // Fetch the service singleton instance to register the student
      // Uses the new logic (Local DB + Queue)
      getIt<AttendanceService>().registerNewStudent(student);

      // UI Feedback
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Student ${student.firstName} registered and queued!",
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Saisie Manuelle")),
      
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    "En cas d'oubli de carte, saisissez les infos ici.",
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),

                  // FIRST NAME
                  TextFormField(
                    controller: _prenomController,
                    textInputAction: TextInputAction.next,
                    // Use Autofill hints (Group's feature)
                    autofillHints: const [AutofillHints.givenName],
                    decoration: const InputDecoration(
                      labelText: "Prénom",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Champ requis' : null,
                  ),
                  const SizedBox(height: 15),

                  // LAST NAME
                  TextFormField(
                    controller: _nomController,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.familyName],
                    decoration: const InputDecoration(
                      labelText: "Nom",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Champ requis' : null,
                  ),
                  const SizedBox(height: 15),

                  // STUDENT ID
                  TextFormField(
                    controller: _studentIdController,
                    textInputAction: TextInputAction.next,
                    keyboardType: TextInputType.number, 
                    decoration: const InputDecoration(
                      labelText: "Numéro Étudiant",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.badge),
                    ),
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Champ requis' : null,
                  ),
                  const SizedBox(height: 15),

                  // LEO ID (Optional)
                  TextFormField(
                    controller: _leoIdController,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submitForm(),
                    decoration: const InputDecoration(
                      labelText: "UID Carte (Facultatif)",
                      border: OutlineInputBorder(),
                      hintText: "Laisser vide si pas de scan",
                      prefixIcon: Icon(Icons.nfc),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // SUBMIT BUTTON
                  // Kept Group's Orange color style
                  ElevatedButton.icon(
                    onPressed: _submitForm,
                    icon: const Icon(Icons.save),
                    label: const Text("ENREGISTRER"),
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
        ),
      ),
    );
  }
}