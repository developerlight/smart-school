import 'package:cloud_firestore/cloud_firestore.dart';

class ClassSchedule {
  final String id;
  final String classId;
  final String subjectId;
  final String teacherId;
  final String day;
  final String startTime; // Format "HH:mm", e.g., "07:00"
  final String endTime;   // Format "HH:mm", e.g., "08:30"

  ClassSchedule({
    required this.id,
    required this.classId,
    required this.subjectId,
    required this.teacherId,
    required this.day,
    required this.startTime,
    required this.endTime,
  });

  // Konversi dari Firestore document ke objek ClassSchedule
  factory ClassSchedule.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return ClassSchedule(
      id: doc.id,
      classId: data['classId'] ?? '',
      subjectId: data['subjectId'] ?? '',
      teacherId: data['teacherId'] ?? '',
      day: data['day'] ?? '',
      startTime: data['startTime'] ?? '',
      endTime: data['endTime'] ?? '',
    );
  }

  // Konversi dari objek ClassSchedule ke Map untuk disimpan di Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'classId': classId,
      'subjectId': subjectId,
      'teacherId': teacherId,
      'day': day,
      'startTime': startTime,
      'endTime': endTime,
    };
  }
}
