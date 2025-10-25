import 'package:equatable/equatable.dart';

class Class extends Equatable {
  final String id;
  final String name;
  final String homeroomTeacherId;
  final String homeroomTeacherName;
  final List<String> studentIds;

  const Class({
    required this.id,
    required this.name,
    required this.homeroomTeacherId,
    required this.homeroomTeacherName,
    this.studentIds = const [],
  });

  // Konversi dari Map (data Firestore) ke objek Class
  factory Class.fromMap(String id, Map<String, dynamic> data) {
    return Class(
      id: id,
      name: data['name'] ?? '',
      homeroomTeacherId: data['homeroomTeacherId'] ?? '',
      homeroomTeacherName: data['homeroomTeacherName'] ?? '',
      studentIds: List<String>.from(data['studentIds'] ?? []),
    );
  }

  // Konversi dari objek Class ke Map untuk disimpan di Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'homeroomTeacherId': homeroomTeacherId,
      'homeroomTeacherName': homeroomTeacherName,
      'studentIds': studentIds,
    };
  }
  
  // Salin objek dengan beberapa perubahan
  Class copyWith({
    String? id,
    String? name,
    String? homeroomTeacherId,
    String? homeroomTeacherName,
    List<String>? studentIds,
  }) {
    return Class(
      id: id ?? this.id,
      name: name ?? this.name,
      homeroomTeacherId: homeroomTeacherId ?? this.homeroomTeacherId,
      homeroomTeacherName: homeroomTeacherName ?? this.homeroomTeacherName,
      studentIds: studentIds ?? this.studentIds,
    );
  }

  @override
  List<Object?> get props => [id, name, homeroomTeacherId, homeroomTeacherName, studentIds];
}
