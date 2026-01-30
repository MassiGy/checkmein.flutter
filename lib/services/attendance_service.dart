import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart'; 
import 'package:http/http.dart' as http;
import 'package:rxdart/rxdart.dart';
import '../models/student.dart';

class AttendanceService {
  String? _sheetApiUrl;

  // Queue to store students locally before sync
  final Queue<Student> _uploadQueue = Queue<Student>();

  // Observable for UI
  final BehaviorSubject<int> _queueLengthSubject = BehaviorSubject<int>.seeded(
    0,
  );
  Stream<int> get queueLengthStream => _queueLengthSubject.stream;

  // Used for exporting data manually in case of network failure.
  List<Student> get queueSnapshot => _uploadQueue.toList();

  // Timer for batch flushing
  Timer? _flushTimer;

  AttendanceService() {
    _startBatchTimer();
  }

  void setSheetUrl(String url) {
    _sheetApiUrl = url;
    if (kDebugMode) {
      print("URL Configured: $_sheetApiUrl");
    }
  }

  /// Adds a student to the queue with the current timestamp (Scan Time)
  void pushStudentQueue(Student student) {
    _uploadQueue.add(student);
    _updateQueueLength();
    if (kDebugMode) {
      print("Student added to queue. Total: ${_uploadQueue.length}");
    }
  }

  void _updateQueueLength() {
    _queueLengthSubject.add(_uploadQueue.length);
  }

  /// Starts the 10-second periodic flush
  void _startBatchTimer() {
    _flushTimer?.cancel();
    _flushTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (_uploadQueue.isNotEmpty &&
          _sheetApiUrl != null &&
          _sheetApiUrl!.isNotEmpty) {
        _flushQueue();
      }
    });
  }

  /// Sends all students in the queue to Google Sheets in one batch
  Future<void> _flushQueue() async {
    // Snapshot current batch to avoid concurrency issues
    // if new students are added during upload
    final int batchSize = _uploadQueue.length;
    final List<Student> batch = [];

    for (int i = 0; i < batchSize; i++) {
      batch.add(_uploadQueue.removeFirst());
    }

    try {
      if (kDebugMode) {
        print("Flushing batch of ${batch.length} students...");
      }
      // Prepare JSON Payload
      // Note: We send .toIso8601String() for the timestamp so
      // as Google Script can parse it
      final Map<String, dynamic> payload = {
        "students": batch
            .map(
              (s) => {
                "no_etudiant": s.studentId,
                "no_leo": s.leoId,
                "prenom": s.firstName,
                "nom": s.lastName,
                "timestamp": s.entryTime?.toIso8601String(),
              },
            )
            .toList(),
      };

      // Send POST Request
      var response = await http.post(
        Uri.parse(_sheetApiUrl!),
        body: jsonEncode(payload),
      );

      // Handle Google Redirect (302)
      if (response.statusCode == 302) {
        final String? redirectUrl = response.headers['location'];
        if (redirectUrl != null) {
          response = await http.get(Uri.parse(redirectUrl));
        }
      }

      if (response.statusCode == 200) {
        if (kDebugMode) {
          print("Batch sync successful: ${response.body}");
        }
        _updateQueueLength();
      } else {
        throw Exception("Server Error: ${response.statusCode}");
      }
    } catch (e) {
      if (kDebugMode) {
        print("Sync failed: $e. Re-queueing students.");
      }
      // On failure, put the batch back at the HEAD of the queue
      for (var student in batch.reversed) {
        _uploadQueue.addFirst(student);
      }
      _updateQueueLength();
    }
  }

  // ==========================================
  // NFC Handling
  // ==========================================

  /// Scans a card, creates a temporary Student object, and adds it to the queue.
  /// Returns the scanned Badge ID.
  Future<String> scanStudentBadge() async {
    // Check Hardware Availability
    var availability = await FlutterNfcKit.nfcAvailability;
    if (availability != NFCAvailability.available) {
      throw Exception("NFC not available (State: $availability)");
    }

    try {
      // Poll for tag (10s timeout)
      // We explicitly look for ISO14443A (Mifare / Student Cards)
      NFCTag tag = await FlutterNfcKit.poll(
        timeout: const Duration(seconds: 10),
        iosAlertMessage: "Hold phone near the student card",
        readIso14443A: true, 
      );

      // Extract Badge ID
      String badgeId = tag.id;
      if (kDebugMode) {
        print("NFC Service: Badge detected -> $badgeId");
      }

      // Create Student Object
      // Note: Filling required fields with placeholders.
      // The Google Sheet logic will map the ID to the real Name.
      Student scannedStudent = Student(
        firstName: "Unknown",
        lastName: "Pending Sync",
        studentId: "N/A",
        leoId: badgeId,          // Real Data from NFC
        entryTime: DateTime.now(), //Real Scan Time
      );

      // Add to local queue (using existing logic)
      pushStudentQueue(scannedStudent);

      return badgeId;

    } catch (e) {
      if (kDebugMode) {
        print("Scan Error: $e");
      }
      rethrow; // Pass error to UI
    } finally {
       
      // Clean up must always finish the session to release hardware
      await FlutterNfcKit.finish();
    }
  }

  void dispose() {
    _flushTimer?.cancel();
    _queueLengthSubject.close();
  }
}
