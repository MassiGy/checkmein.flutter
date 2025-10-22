class Student {
  final String firstName;
  final String lastName;
  final String studentId;
  final String studentCardNumber;

  Student({
    required this.firstName,
    required this.lastName,
    required this.studentId,
    required this.studentCardNumber,
  });

  /// Returns the student data as an array (List)
  /// to be used with the Apps Script `appendRow` call
  List<String> toArray() {
    return [
      firstName,
      lastName,
      studentId,
      studentCardNumber,
    ];
  }

  /// Optional: Convert to JSON if needed
  Map<String, dynamic> toJson() => {
    'firstName': firstName,
    'lastName': lastName,
    'studentId': studentId,
    'studentCardNumber': studentCardNumber,
  };

  /// Optional: Create from JSON
  factory Student.fromJson(Map<String, dynamic> json) => Student(
    firstName: json['firstName'],
    lastName: json['lastName'],
    studentId: json['studentId'],
    studentCardNumber: json['studentCardNumber'],
  );
}
