import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/attendance_service.dart';
import '../utils/locator.dart';

class StudentFormScreen extends StatefulWidget {
  final String scannedUid;

  const StudentFormScreen({super.key, required this.scannedUid});

  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _studentIdCtrl = TextEditingController();

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _studentIdCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final service = getIt<AttendanceService>();

      // Create Model
      // We force the scanType to NFC since this screen is only reachable via NFC
      final newStudent = Student(
        firstName: _firstNameCtrl.text.trim(),
        lastName: _lastNameCtrl.text.trim(),
        studentId: _studentIdCtrl.text.trim(),
        leoId: widget.scannedUid,
        entryTime: DateTime.now(),
        scanType: "Carte (NFC)", 
      );

      // Register via Service (Local DB + Queue)
      service.registerNewStudent(newStudent);

      // Feedback & Navigation
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Student registered and checked in! ✅"),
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
      appBar: AppBar(title: const Text("Nouvel Étudiant")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: ConstrainedBox(
           // Constraint to keep form looking good on tablets/landscape
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Visual Feedback for the Scanned UID
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.nfc, color: Colors.blue),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Carte inconnue détectée", 
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            Text(
                              widget.scannedUid, 
                              style: const TextStyle(
                                fontWeight: FontWeight.bold, 
                                fontFamily: 'Monospace',
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // FIRST NAME
                TextFormField(
                  controller: _firstNameCtrl,
                  decoration: const InputDecoration(
                    labelText: "Prénom", 
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  autofillHints: const [AutofillHints.givenName],
                  textInputAction: TextInputAction.next,
                  validator: (v) => v!.isEmpty ? "Requis" : null,
                ),
                const SizedBox(height: 16),

                // LAST NAME
                TextFormField(
                  controller: _lastNameCtrl,
                  decoration: const InputDecoration(
                    labelText: "Nom", 
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  autofillHints: const [AutofillHints.familyName],
                  textInputAction: TextInputAction.next,
                  validator: (v) => v!.isEmpty ? "Requis" : null,
                ),
                const SizedBox(height: 16),

                // STUDENT ID
                TextFormField(
                  controller: _studentIdCtrl,
                  decoration: const InputDecoration(
                    labelText: "N° Étudiant", 
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.badge),
                  ),
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  validator: (v) => v!.isEmpty ? "Requis" : null,
                ),
                const SizedBox(height: 32),

                // SUBMIT BUTTON
                ElevatedButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.save),
                  label: const Text("ENREGISTRER & ÉMARGER"),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: Colors.blue, 
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}