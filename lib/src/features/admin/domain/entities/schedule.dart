import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Schedule {
  final String id;
  final String academicYearId;
  final String classId;
  final String className;
  final String day;
  final String subjectId;
  final String subjectName;
  final String teacherId;
  final String teacherName;
  final String startTime; // Simpan sebagai 'HH:mm'
  final String endTime; // Simpan sebagai 'HH:mm'

  Schedule({
    required this.id,
    required this.academicYearId,
    required this.classId,
    required this.className,
    required this.day,
    required this.subjectId,
    required this.subjectName,
    required this.teacherId,
    required this.teacherName,
    required this.startTime,
    required this.endTime,
  });

  // Helper untuk mengubah TimeOfDay menjadi String 'HH:mm'
  static String formatTimeOfDay(TimeOfDay tod) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, tod.hour, tod.minute);
    return '${tod.hour.toString().padLeft(2, '0')}:${tod.minute.toString().padLeft(2, '0')}';
  }

  // Helper untuk mengubah String 'HH:mm' menjadi TimeOfDay
  static TimeOfDay parseTime(String time) {
    final parts = time.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  TimeOfDay get startTimeOfDay => parseTime(startTime);
  TimeOfDay get endTimeOfDay => parseTime(endTime);

  factory Schedule.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Schedule(
      id: doc.id,
      academicYearId: data['academicYearId'] ?? '',
      classId: data['classId'] ?? '',
      className: data['className'] ?? '',
      day: data['day'] ?? '',
      subjectId: data['subjectId'] ?? '',
      subjectName: data['subjectName'] ?? '',
      teacherId: data['teacherId'] ?? '',
      teacherName: data['teacherName'] ?? '',
      startTime: data['startTime'] ?? '00:00',
      endTime: data['endTime'] ?? '00:00',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'academicYearId': academicYearId,
      'classId': classId,
      'className': className,
      'day': day,
      'subjectId': subjectId,
      'subjectName': subjectName,
      'teacherId': teacherId,
      'teacherName': teacherName,
      'startTime': startTime,
      'endTime': endTime,
    };
  }
}
