class Student {
  final String firstName;
  final String lastName;
  final String studentId;
  final String leoId;
  final DateTime? entryTime;
  final DateTime? exitTime; 
  final String scanType;  

  Student({
    required this.firstName,
    required this.lastName,
    required this.studentId,
    required this.leoId,
    this.entryTime,
    this.exitTime,
    this.scanType = "Carte (NFC)", 
  });

  // Standard CopyWith for immutability
  Student copyWith({
    DateTime? entryTime,
    DateTime? exitTime,
    String? scanType,
  }) {
    return Student(
      firstName: firstName,
      lastName: lastName,
      studentId: studentId,
      leoId: leoId,
      entryTime: entryTime ?? this.entryTime,
      exitTime: exitTime ?? this.exitTime,
      scanType: scanType ?? this.scanType,
    );
  }

  // Local Storage Decoder (Expects keys from toJson)
  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      firstName: json['prenom'] ?? '',
      lastName: json['nom'] ?? '',
      studentId: json['no_etudiant'] ?? '',
      leoId: json['no_leo'] ?? '',
      entryTime: json['entree'] != null 
          ? DateTime.parse(json['entree']) 
          : null,
      exitTime: json['sortie'] != null 
          ? DateTime.parse(json['sortie']) 
          : null,
      scanType: json['type'] ?? "Carte (NFC)",
    );
  }

  // JSON Encoder (Used for API & Local Storage)
  // Maps fields to French keys to match Google Script requirements
  Map<String, dynamic> toJson() {
    return {
      'prenom': firstName,
      'nom': lastName,
      'no_etudiant': studentId,
      'no_leo': leoId,
      'entree': entryTime?.toIso8601String(),
      'sortie': exitTime?.toIso8601String(),
      'type': scanType,
    };
  }
}