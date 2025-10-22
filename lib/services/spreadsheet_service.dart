// lib/services/sheet_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;

class SheetService {
  String? _endpoint;

  // Set this from QR scan or app config
  void setEndpoint(String url) {
    _endpoint = url;
  }

  Future<void> writeMessage(String message) async {
    if (_endpoint == null || _endpoint!.isEmpty) {
      throw Exception('Google Apps Script endpoint is not set.');
    }

    final response = await http.post(
      Uri.parse(_endpoint!),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'message': message}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to write to Google Sheet: ${response.body}');
    }
  }
}
