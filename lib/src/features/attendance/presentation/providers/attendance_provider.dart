import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/attendance.dart';
import '../../domain/entities/attendance_status.dart';

class AttendanceProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionPath = 'attendances';

  bool _isLoading = false;
  String? _error;
  
  Map<String, Map<String, int>> _attendanceReport = {};
  Map<DateTime, AttendanceStatus> _studentHistory = {};

  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, Map<String, int>> get attendanceReport => _attendanceReport;
  Map<DateTime, AttendanceStatus> get studentHistory => _studentHistory;

  void clearReport() {
    _attendanceReport = {};
    notifyListeners();
  }

  Future<void> getStudentAttendanceHistory(String studentId, int year, int month) async {
    _setLoading(true);
    try {
      final DateTime startDate = DateTime(year, month, 1);
      final DateTime endDate = (month == 12)
          ? DateTime(year + 1, 1, 1)
          : DateTime(year, month + 1, 1);

      final snapshot = await _firestore
          .collection(_collectionPath)
          .where('studentId', isEqualTo: studentId)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('date', isLessThan: Timestamp.fromDate(endDate))
          .get();

      final Map<DateTime, AttendanceStatus> historyData = {};
      for (final doc in snapshot.docs) {
        final attendance = Attendance.fromMap(doc.id, doc.data());
        final date = DateTime.utc(attendance.date.year, attendance.date.month, attendance.date.day);
        historyData[date] = attendance.status;
      }

      _studentHistory = historyData;
      _setError(null);
    } catch (e, s) {
      _handleError('Gagal memuat riwayat absensi: $e', s, e);
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> saveAttendances(List<Attendance> attendances) async {
    if (attendances.isEmpty) return true;
    _setLoading(true);
    try {
      final WriteBatch batch = _firestore.batch();
      final classId = attendances.first.classId;
      final date = attendances.first.date;
      final academicYearId = attendances.first.academicYearId;
      final subjectId = attendances.first.subjectId;

      Query query = _firestore
          .collection(_collectionPath)
          .where('classId', isEqualTo: classId)
          .where('date', isEqualTo: Timestamp.fromDate(DateTime(date.year, date.month, date.day)))
          .where('academicYearId', isEqualTo: academicYearId);

      if (subjectId != null) {
        query = query.where('subjectId', isEqualTo: subjectId);
      }

      final oldDocs = await query.get();

      for (final doc in oldDocs.docs) {
        batch.delete(doc.reference);
      }

      for (final attendance in attendances) {
        final docRef = _firestore.collection(_collectionPath).doc(); 
        batch.set(docRef, attendance.toMap());
      }

      await batch.commit();
      _setError(null);
      return true;
    } catch (e, s) {
      _handleError('Gagal menyimpan data absensi: $e', s, e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<Map<String, Attendance>> getAttendancesForClass(
    String classId, 
    DateTime date, 
    String academicYearId, {
    String? subjectId,
  }) async {
    _setLoading(true);
    try {
      Query query = _firestore
          .collection(_collectionPath)
          .where('classId', isEqualTo: classId)
          .where('date', isEqualTo: Timestamp.fromDate(DateTime(date.year, date.month, date.day)))
          .where('academicYearId', isEqualTo: academicYearId);

      if (subjectId != null) {
        query = query.where('subjectId', isEqualTo: subjectId);
      }

      final snapshot = await query.get();

      final Map<String, Attendance> attendanceMap = {};
      for (var doc in snapshot.docs) {
        // --- PERBAIKAN: Casting eksplisit untuk keamanan tipe data ---
        final data = doc.data() as Map<String, dynamic>; 
        final attendance = Attendance.fromMap(doc.id, data);
        attendanceMap[attendance.studentId] = attendance;
      }
      _setError(null);
      return attendanceMap;
    } catch (e, s) {
      _handleError('Gagal mengambil data absensi: $e', s, e);
      return {};
    } finally {
      _setLoading(false);
    }
  }

  Future<void> getAttendanceReport(String classId, int year, int month) async {
    _setLoading(true);
    _attendanceReport = {};
    try {
      final DateTime startDate = DateTime(year, month, 1);
      final DateTime endDate = (month == 12)
          ? DateTime(year + 1, 1, 1)
          : DateTime(year, month + 1, 1);

      final snapshot = await _firestore
          .collection(_collectionPath)
          .where('classId', isEqualTo: classId)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('date', isLessThan: Timestamp.fromDate(endDate))
          .get();

      final Map<String, Map<String, int>> reportData = {};

      for (final doc in snapshot.docs) {
        // --- PERBAIKAN: Casting eksplisit untuk keamanan tipe data ---
        final data = doc.data() as Map<String, dynamic>;
        final attendance = Attendance.fromMap(doc.id, data);
        final studentId = attendance.studentId;
        final statusString = attendance.status.displayName;

        reportData.putIfAbsent(studentId, () => {
          'Hadir': 0,
          'Sakit': 0,
          'Izin': 0,
          'Alpa': 0,
        });

        if (reportData[studentId]!.containsKey(statusString)) {
          reportData[studentId]![statusString] = reportData[studentId]![statusString]! + 1;
        }
      }

      _attendanceReport = reportData;
      _setError(null);
    } catch (e, s) {
      _handleError('Gagal memuat laporan absensi: $e', s, e);
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    if (_isLoading == value) return;
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    if (_error == message) return;
    _error = message;
    notifyListeners();
  }

  void _handleError(String message, StackTrace stackTrace, Object error) {
    log(message, stackTrace: stackTrace, error: error);
    _setError(message);
  }
}
