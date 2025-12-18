class Student {
  final String firstName;
  final String lastName;
  final String studentId;
  final String leoId;
  final DateTime? entryTime;
  final DateTime? exitTime;

  Student({
    required this.firstName,
    required this.lastName,
    required this.studentId,
    required this.leoId,
    this.entryTime,
    this.exitTime,
  });

  // Deep Copy & update the exit time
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

  // toJson encoder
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
