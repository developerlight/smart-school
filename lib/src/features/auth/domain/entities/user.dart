import 'package:cloud_firestore/cloud_firestore.dart';

class User {
  final String uid;
  final String email;
  final String role;
  final String? name; // Nama bisa jadi null awalnya

  User({
    required this.uid,
    required this.email,
    required this.role,
    this.name,
  });

  // Factory constructor untuk membuat instance User dari Firestore document
  factory User.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return User(
      uid: doc.id,
      email: data['email'] ?? '',
      role: data['role'] ?? 'student', // Default ke student jika tidak ada role
      name: data['name'],
    );
  }
}
