// lib/home.dart

import 'package:checkmein/modals/student.dart';
import 'package:checkmein/services/spreadsheet_service.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';


final getIt = GetIt.instance;

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final _formKey = GlobalKey<FormState>();

  final _endpointController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _studentIdController = TextEditingController();
  final _cardNumberController = TextEditingController();

  late SheetService _sheetService;
  String _status = '';

  @override
  void initState() {
    super.initState();
    _sheetService = getIt<SheetService>();
  }

  void _submit() async {
    final endpoint = _endpointController.text.trim();

    if (endpoint.isEmpty) {
      setState(() => _status = '❌ Web App endpoint is required.');
      return;
    }

    if (!_formKey.currentState!.validate()) {
      setState(() => _status = '❌ Please fill out all fields.');
      return;
    }

    final student = Student(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      studentId: _studentIdController.text.trim(),
      studentCardNumber: _cardNumberController.text.trim(),
    );

    try {
      _sheetService.setEndpoint(endpoint);
      await _sheetService.writeMessage(student.toArray());

      setState(() {
        _status = '✅ Submitted: ${student.firstName} ${student.lastName}';
        _firstNameController.clear();
        _lastNameController.clear();
        _studentIdController.clear();
        _cardNumberController.clear();
      });
    } catch (e) {
      print(e);
      setState(() => _status = '❌ Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Student Check-in')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _endpointController,
              decoration: const InputDecoration(
                labelText: 'Web App Endpoint URL',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _firstNameController,
                    decoration: const InputDecoration(
                      labelText: 'First Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                    value!.isEmpty ? 'First name is required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _lastNameController,
                    decoration: const InputDecoration(
                      labelText: 'Last Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                    value!.isEmpty ? 'Last name is required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _studentIdController,
                    decoration: const InputDecoration(
                      labelText: 'Student ID',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                    value!.isEmpty ? 'Student ID is required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _cardNumberController,
                    decoration: const InputDecoration(
                      labelText: 'Student Card Number',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                    value!.isEmpty ? 'Card number is required' : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submit,
              child: const Text('Submit to Sheet'),
            ),
            const SizedBox(height: 20),
            Text(_status),
          ],
        ),
      ),
    );
  }
}
