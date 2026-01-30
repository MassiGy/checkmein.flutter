import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/student.dart';

class LocalStorageService {
  // Key used to persist data in SharedPreferences
  static const String _storageKey = 'known_students_v1';

  /// Loads all known students from device storage
  Future<Map<String, Student>> loadStudents() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_storageKey);

    // Return empty map if no data found
    if (jsonString == null) return {};

    try {
      // Decode Logic: String -> Map<UID, Json> -> Map<UID, Student>
      final Map<String, dynamic> decoded = json.decode(jsonString);
      
      return decoded.map((key, value) {
        return MapEntry(key, Student.fromJson(value));
      });
    } catch (e) {
      if (kDebugMode) {
        print("LocalStorage Error: $e");
      }
      // In case of corruption, return empty to avoid crash
      return {};
    }
  }

  /// Persists the entire student map to storage
  Future<void> saveStudents(Map<String, Student> students) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Serialize: Map<UID, Student> -> JSON String
    final String encoded = json.encode(
      students.map((key, value) => MapEntry(key, value.toJson())),
    );
    
    await prefs.setString(_storageKey, encoded);
  }
}