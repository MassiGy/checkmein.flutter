// lib/services/sheet_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;

class SheetService {
  String? _endpoint;

  // Set this from QR scan or manual input
  void setEndpoint(String url) {
    _endpoint = url;
  }

  /// Write a row of student data (as a list of strings) to the sheet
  Future<void> writeMessage(List<String> messageArray) async {
    if (_endpoint == null || _endpoint!.isEmpty) {
      throw Exception('Google Apps Script endpoint is not set.');
    }

    final body = jsonEncode({
      'message': messageArray,
    });
    print(body);

    final response = await http.post(
      Uri.parse(_endpoint!),
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode != 200) {
      throw Exception(
          'Failed to write to Google Sheet: ${response.statusCode} ${response.body}');
    }
  }
}
