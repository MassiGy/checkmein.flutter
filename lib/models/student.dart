class Student {
  final String firstName;
  final String lastName;
  final String studentId; // Numéro étudiant
  final String leoId; // Numéro léocarte
  final DateTime? entryTime; // Heure d'arrivée
  final DateTime? exitTime; // Heure de sortie

  Student({
    required this.firstName,
    required this.lastName,
    required this.studentId,
    required this.leoId,
    this.entryTime,
    this.exitTime,
  });

  // Méthode utilitaire pour copier l'objet avec une heure de sortie mise à jour
  Student copyWithExitTime(DateTime time) {
    return Student(
      firstName: firstName,
      lastName: lastName,
      studentId: studentId,
      leoId: leoId,
      entryTime: entryTime,
      exitTime: time,
    );
  }

  // Conversion en Map pour l'envoi vers Google Sheets
  Map<String, dynamic> toJson() {
    return {
      'prenom': firstName,
      'nom': lastName,
      'no_etudiant': studentId,
      'no_leo': leoId,
      'entree': entryTime?.toIso8601String(),
      'sortie': exitTime?.toIso8601String(),
    };
  }
}
