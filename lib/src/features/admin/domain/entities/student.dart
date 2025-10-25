import 'package:cloud_firestore/cloud_firestore.dart';

class Student {
  final String id;
  final String name;
  final String nis; // Nomor Induk Siswa
  final String email;
  final String studentClass; // Kelas, misal: "X IPA 1"

  Student({
    required this.id,
    required this.name,
    required this.nis,
    required this.email,
    required this.studentClass,
  });

  factory Student.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Student(
      id: doc.id,
      name: data['name'] ?? '',
      nis: data['nis'] ?? '',
      email: data['email'] ?? '',
      studentClass: data['studentClass'] ?? '',
    );
  }
}
