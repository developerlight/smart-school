import 'package:cloud_firestore/cloud_firestore.dart';
import './attendance_status.dart';

class Attendance {
  final String id;
  final String studentId;
  final String classId;
  final DateTime date;
  final AttendanceStatus status;
  final String? notes;
  final String academicYearId;
  // --- PENAMBAHAN FIELD KRUSIAL ---
  final String? subjectId;
  final String? subjectName;

  Attendance({
    required this.id,
    required this.studentId,
    required this.classId,
    required this.date,
    required this.status,
    this.notes,
    required this.academicYearId,
    this.subjectId,      // Tambahkan di konstruktor
    this.subjectName,    // Tambahkan di konstruktor
  });

  // Konversi dari Map (data Firestore) ke objek Attendance
  factory Attendance.fromMap(String id, Map<String, dynamic> data) {
    return Attendance(
      id: id,
      studentId: data['studentId'] as String,
      classId: data['classId'] as String,
      date: (data['date'] as Timestamp).toDate(),
      status: AttendanceStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => AttendanceStatus.alpa,
      ),
      notes: data['notes'] as String?,
      academicYearId: data['academicYearId'] as String,
      // --- Ambil data baru, buat jadi opsional ---
      subjectId: data['subjectId'] as String?,
      subjectName: data['subjectName'] as String?,
    );
  }

  // Konversi dari objek Attendance ke Map untuk disimpan di Firestore
  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'classId': classId,
      'date': Timestamp.fromDate(date),
      'status': status.name,
      'notes': notes,
      'academicYearId': academicYearId,
      // --- Simpan data baru ---
      'subjectId': subjectId,
      'subjectName': subjectName,
    };
  }

  // Salin objek dengan beberapa perubahan
  Attendance copyWith({
    String? id,
    String? studentId,
    String? classId,
    DateTime? date,
    AttendanceStatus? status,
    String? notes,
    String? academicYearId,
    String? subjectId,
    String? subjectName,
  }) {
    return Attendance(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      classId: classId ?? this.classId,
      date: date ?? this.date,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      academicYearId: academicYearId ?? this.academicYearId,
      subjectId: subjectId ?? this.subjectId,
      subjectName: subjectName ?? this.subjectName,
    );
  }
}
