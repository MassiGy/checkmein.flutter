import 'dart:async';
import 'dart:collection';
import 'package:rxdart/rxdart.dart';
import '../models/student.dart';

class AttendanceService {
  // L'URL du Google Sheet (récupérée via QR Code)
  String? _sheetApiUrl;

  // La Queue qui stocke les étudiants en attente de sync
  final Queue<Student> _uploadQueue = Queue<Student>();

  // Observable pour suivre la taille de la queue (état de sync)
  // BehaviorSubject permet aux nouveaux abonnés de recevoir la dernière valeur émise.
  final BehaviorSubject<int> _queueLengthSubject = BehaviorSubject<int>.seeded(
    0,
  );

  // Stream public exposé aux composants UI
  Stream<int> get queueLengthStream => _queueLengthSubject.stream;

  // Constructeur
  AttendanceService() {
    // On lance un worker qui surveille la queue périodiquement
    _startBackgroundSync();
  }

  // Configuration de l'URL via le scan QR Code
  void setSheetUrl(String url) {
    _sheetApiUrl = url;
    print("URL Google Sheet configurée: $_sheetApiUrl");
  }

  // Méthode pour ajouter un étudiant dans la queue (push_student_queue)
  void pushStudentQueue(Student student) {
    // Ici, on pourrait ajouter une logique pour vérifier si c'est une entrée ou une sortie
    // Pour l'exemple, on push simplement dans la queue.
    _uploadQueue.add(student);

    // On met à jour l'observable pour que l'UI réagisse
    _updateQueueLength();
  }

  void _updateQueueLength() {
    _queueLengthSubject.add(_uploadQueue.length);
  }

  // Processus de synchronisation (worker)
  void _startBackgroundSync() {
    // Vérifie la queue toutes les 5 secondes (simulation de process background)
    Timer.periodic(const Duration(seconds: 5), (timer) async {
      if (_uploadQueue.isNotEmpty && _sheetApiUrl != null) {
        await _processQueue();
      }
    });
  }

  Future<void> _processQueue() async {
    // On prend le premier étudiant sans le retirer tout de suite (au cas où ça fail)
    final studentToSync = _uploadQueue.first;

    try {
      print(
        "Tentative de sync pour : ${studentToSync.firstName} vers $_sheetApiUrl",
      );

      // SIMULATION de l'appel HTTP vers Google Sheet
      // Dans la réalité: await http.post(Uri.parse(_sheetApiUrl), body: studentToSync.toJson());
      await Future.delayed(const Duration(milliseconds: 1000));

      // Si succès, on retire de la queue
      _uploadQueue.removeFirst();
      _updateQueueLength();
      print("Sync réussie. Restant dans la queue : ${_uploadQueue.length}");
    } catch (e) {
      print("Erreur de sync: $e. On réessaiera plus tard.");
    }
  }

  // Nettoyage lors de la fermeture de l'app (optionnel)
  void dispose() {
    _queueLengthSubject.close();
  }
}
