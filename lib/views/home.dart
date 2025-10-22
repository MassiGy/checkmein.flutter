// lib/home.dart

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
  final _controller = TextEditingController();
  final _endpointController = TextEditingController();

  late SheetService _sheetService;
  String _status = '';

  @override
  void initState() {
    super.initState();
    _sheetService = getIt<SheetService>();
  }

  void _submit() async {
    final endpoint = _endpointController.text.trim();
    final message = _controller.text.trim();

    if (endpoint.isEmpty || message.isEmpty) {
      setState(() => _status = '❌ Endpoint and message are required.');
      return;
    }

    try {
      _sheetService.setEndpoint(endpoint);
      await _sheetService.writeMessage(message);
      setState(() => _status = '✅ Message sent: "$message"');
      _controller.clear();
    } catch (e) {
      print(e);
      setState(() => _status = '❌ Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Send to Google Sheet')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _endpointController,
              decoration: const InputDecoration(
                labelText: 'Google Apps Script Web App URL',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Message to write',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _submit,
              child: const Text('Send to Sheet'),
            ),
            const SizedBox(height: 20),
            Text(_status),
          ],
        ),
      ),
    );
  }
}
