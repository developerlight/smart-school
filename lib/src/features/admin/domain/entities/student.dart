import 'package:cloud_firestore/cloud_firestore.dart';

class Student {
  final String id;
  final String name;
  final String nis; // Nomor Induk Siswa
  final String email;
  final String? classId; // ID kelas tempat siswa terdaftar, bisa null

  Student({
    required this.id,
    required this.name,
    required this.nis,
    required this.email,
    this.classId,
  });

  // Factory constructor untuk membuat instance Student dari dokumen Firestore
  factory Student.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Student(
      id: doc.id,
      name: data['name'] ?? '',
      nis: data['nis'] ?? '',
      email: data['email'] ?? '',
      classId: data['classId'], // classId bisa null
    );
  }

  // Method untuk mengubah instance Student menjadi Map agar bisa disimpan ke Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'nis': nis,
      'email': email,
      'classId': classId,
    };
  }
  
  // Method untuk membuat salinan instance Student dengan beberapa field yang diperbarui
  Student copyWith({
    String? id,
    String? name,
    String? nis,
    String? email,
    String? classId,
  }) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      nis: nis ?? this.nis,
      email: email ?? this.email,
      classId: classId ?? this.classId,
    );
  }
}
