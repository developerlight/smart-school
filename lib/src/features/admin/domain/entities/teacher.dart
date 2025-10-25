import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class Teacher extends Equatable {
  final String id;
  final String name;
  final String nik;
  final String email;

  const Teacher({
    required this.id,
    required this.name,
    required this.nik, // Nomor Induk Kependudukan untuk guru
    required this.email,
  });

  @override
  List<Object?> get props => [id, name, nik, email];

  // Konversi dari DocumentSnapshot Firestore ke objek Teacher
  factory Teacher.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Teacher(
      id: doc.id,
      name: data['name'] ?? '',
      nik: data['nik'] ?? '',
      email: data['email'] ?? '',
    );
  }

  // Konversi dari objek Teacher ke Map untuk disimpan di Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'nik': nik,
      'email': email,
    };
  }

  // Salin objek dengan beberapa field yang diubah
  Teacher copyWith({
    String? id,
    String? name,
    String? nik,
    String? email,
  }) {
    return Teacher(
      id: id ?? this.id,
      name: name ?? this.name,
      nik: nik ?? this.nik,
      email: email ?? this.email,
    );
  }
}
