import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// --- PERBAIKAN: Menggunakan entitas Schedule yang benar ---
import '../../domain/entities/schedule.dart';
import '../../domain/entities/teacher.dart';
import '../../domain/entities/subject.dart';

class ScheduleProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionPath = 'schedules';
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  // --- PERBAIKAN: Mengganti ClassSchedule menjadi Schedule ---
  Stream<List<Schedule>> getSchedulesStream(String classId) {
    return _firestore
        .collection(_collectionPath)
        .where('classId', isEqualTo: classId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Schedule.fromFirestore(doc)).toList())
        .handleError((error) {
          _error = 'Gagal memuat jadwal: $error';
          notifyListeners();
          return [];
        });
  }

  // --- FITUR BARU: Mendapatkan jadwal untuk seorang guru pada hari tertentu ---
  Future<List<Schedule>> getSchedulesForTeacher({
    required String teacherId,
    required String day,
    required String academicYearId,
  }) async {
    try {
      final snapshot = await _firestore
          .collection(_collectionPath)
          .where('teacherId', isEqualTo: teacherId)
          .where('day', isEqualTo: day)
          .where('academicYearId', isEqualTo: academicYearId)
          .get();
          
      if (snapshot.docs.isEmpty) {
        return [];
      }
      
      return snapshot.docs.map((doc) => Schedule.fromFirestore(doc)).toList();
    } catch (e) {
      _error = 'Gagal mengambil jadwal guru: $e';
      notifyListeners();
      // Lemparkan kembali error untuk ditangani oleh FutureBuilder
      throw Exception(_error);
    }
  }

  Future<List<Teacher>> getTeachers() async {
    final snapshot = await _firestore.collection('teachers').orderBy('name').get();
    return snapshot.docs.map((doc) => Teacher.fromFirestore(doc)).toList();
  }

  Future<List<Subject>> getSubjects() async {
    final snapshot = await _firestore.collection('subjects').orderBy('name').get();
    return snapshot.docs.map((doc) => Subject.fromFirestore(doc)).toList();
  }

  // --- PERBAIKAN: Mengganti ClassSchedule menjadi Schedule ---
  Future<bool> addSchedule(Schedule schedule) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      await _firestore.collection(_collectionPath).add(schedule.toFirestore());
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Terjadi kesalahan saat menambah jadwal: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // --- PERBAIKAN: Mengganti ClassSchedule menjadi Schedule ---
  Future<bool> updateSchedule(Schedule schedule) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _firestore.collection(_collectionPath).doc(schedule.id).update(schedule.toFirestore());
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Terjadi kesalahan saat memperbarui jadwal: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteSchedule(String scheduleId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _firestore.collection(_collectionPath).doc(scheduleId).delete();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Terjadi kesalahan saat menghapus jadwal: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
