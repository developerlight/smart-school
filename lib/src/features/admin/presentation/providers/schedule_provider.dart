import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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

  // Stream untuk mendapatkan jadwal berdasarkan ID kelas
  Stream<List<ClassSchedule>> getSchedulesStream(String classId) {
    return _firestore
        .collection(_collectionPath)
        .where('classId', isEqualTo: classId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => ClassSchedule.fromFirestore(doc)).toList())
        .handleError((error) {
          _error = 'Gagal memuat jadwal: $error';
          notifyListeners();
          return [];
        });
  }

  // Helper untuk mendapatkan semua guru (untuk dropdown)
  Future<List<Teacher>> getTeachers() async {
    final snapshot = await _firestore.collection('teachers').orderBy('name').get();
    return snapshot.docs.map((doc) => Teacher.fromFirestore(doc)).toList();
  }

  // Helper untuk mendapatkan semua mata pelajaran (untuk dropdown)
  Future<List<Subject>> getSubjects() async {
    final snapshot = await _firestore.collection('subjects').orderBy('name').get();
    return snapshot.docs.map((doc) => Subject.fromFirestore(doc)).toList();
  }

  // Menambah jadwal baru
  Future<bool> addSchedule(ClassSchedule schedule) async {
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

  // Memperbarui jadwal
  Future<bool> updateSchedule(ClassSchedule schedule) async {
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

  // Menghapus jadwal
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
