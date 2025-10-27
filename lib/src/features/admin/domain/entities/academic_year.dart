import 'package:cloud_firestore/cloud_firestore.dart';

class AcademicYear {
  final String id;
  final String name;
  final bool isActive;

  AcademicYear({required this.id, required this.name, required this.isActive});

  factory AcademicYear.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return AcademicYear(
      id: doc.id,
      name: data['name'] ?? '',
      isActive: data['isActive'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'isActive': isActive,
    };
  }
}
