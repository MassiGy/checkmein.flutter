import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:http/http.dart' as http;
import 'package:rxdart/rxdart.dart';
import '../models/student.dart';
import 'local_storage_service.dart';

class AttendanceService extends ChangeNotifier {
  String? _sheetApiUrl;

  // Services & State
  final LocalStorageService _localStorage = LocalStorageService();
  Map<String, Student> _knownStudents = {}; 
  
  // Queue to store students locally before sync
  final Queue<Student> _uploadQueue = Queue<Student>();

  // Observable for UI
  final BehaviorSubject<int> _queueLengthSubject = BehaviorSubject<int>.seeded(0);
  Stream<int> get queueLengthStream => _queueLengthSubject.stream;
  List<Student> get queueSnapshot => _uploadQueue.toList();

  // Timer for batch flushing
  Timer? _flushTimer;

  AttendanceService() {
    _loadCache();
    _startBatchTimer();
  }

  void setSheetUrl(String url) {
    _sheetApiUrl = url;
    if (kDebugMode) {
      print("URL Configured: $_sheetApiUrl");
    }
  }

  // Load local DB into RAM
  Future<void> _loadCache() async {
    _knownStudents = await _localStorage.loadStudents();
    if (kDebugMode) {
      print("Cache loaded: ${_knownStudents.length} students");
    }
  }

  // ==========================================
  // LOGIC FLOWS
  // ==========================================

  // Check if student exists in local DB
  Student? getStudentByUid(String uid) {
    return _knownStudents[uid];
  }

  // Register new student (Form Submit) -> Save Local + Queue
  Future<void> registerNewStudent(Student student) async {
    _knownStudents[student.leoId] = student;
    await _localStorage.saveStudents(_knownStudents);
    _pushStudentQueue(student);
  }

  // Existing Student Scan -> Update time & Queue
  void recordStudentPassage(Student student) {
    final checkIn = student.copyWith(
      entryTime: DateTime.now(),
      scanType: "Carte (NFC)",
    );
    _pushStudentQueue(checkIn);
  }

  // Adds a student to the queue
  void _pushStudentQueue(Student student) {
    _uploadQueue.add(student);
    _updateQueueLength();
  }

  void _updateQueueLength() {
    _queueLengthSubject.add(_uploadQueue.length);
  }

  // Starts the 10-second periodic flush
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

  // Sends all students in the queue to Google Sheets in one batch
  Future<void> _flushQueue() async {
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
      final Map<String, dynamic> payload = {
        "students": batch.map((s) => {
          "no_etudiant": s.studentId,
          "no_leo": s.leoId,
          "prenom": s.firstName,
          "nom": s.lastName,
          "timestamp": s.entryTime?.toIso8601String(),
          "type": s.scanType, // Added for analytics
        }).toList(),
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
          print("Batch sync successful");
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

  // Scans a card and returns the UID
  Future<String> scanCardUid() async {
    var availability = await FlutterNfcKit.nfcAvailability;
    if (availability != NFCAvailability.available) {
      throw Exception("NFC not available");
    }

    try {
      // Poll for tag (10s timeout)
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
      return tag.id;
    } finally {
      await FlutterNfcKit.finish();
    }
  }

  @override
  void dispose() {
    _flushTimer?.cancel();
    _queueLengthSubject.close();
    super.dispose();
  }
}