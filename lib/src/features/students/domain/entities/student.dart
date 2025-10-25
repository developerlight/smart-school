import 'package:cloud_firestore/cloud_firestore.dart';

class Student {
  final String id;
  final String name;
  final String nis; // Nomor Induk Siswa
  final String email;
  final String? profileImageUrl;

  Student({
    required this.id,
    required this.name,
    required this.nis,
    required this.email,
    this.profileImageUrl,
  });

  factory Student.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data()! as Map<String, dynamic>;
    return Student(
      id: doc.id,
      name: data['name'] ?? 'Nama tidak diketahui',
      nis: data['nis'] ?? 'NIS tidak diketahui',
      email: data['email'] ?? 'Email tidak diketahui',
      profileImageUrl: data['profileImageUrl'],
    );
  }
}
