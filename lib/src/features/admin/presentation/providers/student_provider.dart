import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/student.dart';
import './class_provider.dart'; // Import ClassProvider

class StudentProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _studentsCollection = 'students';
  final String _classesCollection = 'classes';

  List<Student> _students = [];
  bool _isLoading = false;
  String? _error;

  List<Student> get students => _students;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchStudents() async {
    if (_isLoading) return;
    _setLoading(true);
    try {
      final snapshot = await _firestore.collection(_studentsCollection).orderBy('name').get();
      _students = snapshot.docs.map((doc) => Student.fromFirestore(doc)).toList();
      _setError(null);
    } catch (e, s) {
      _handleError("Gagal mengambil data siswa: $e", s, e);
    } finally {
      _setLoading(false);
    }
  }

  Stream<List<Student>> getStudentsByClassId(String classId) {
    return _firestore
        .collection(_studentsCollection)
        .where('classId', isEqualTo: classId)
        .orderBy('name')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Student.fromFirestore(doc)).toList())
        .handleError((e, s) {
          _handleError('Gagal memuat siswa di kelas: $e', s, e);
        });
  }

  Stream<List<Student>> getUnassignedStudents() {
    return _firestore
        .collection(_studentsCollection)
        .where('classId', isNull: true)
        .orderBy('name')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Student.fromFirestore(doc)).toList())
        .handleError((e, s) {
          _handleError('Gagal memuat siswa tanpa kelas: $e', s, e);
        });
  }

  Student? findStudentByEmail(String? email) {
    if (email == null || _students.isEmpty) return null;
    try {
      return _students.firstWhere((student) => student.email.toLowerCase() == email.toLowerCase());
    } catch (e) {
      return null;
    }
  }

  Future<bool> addStudent({ required String name, required String nis, required String email }) async {
    try {
      await _firestore.collection(_studentsCollection).add({
        'name': name,
        'nis': nis,
        'email': email,
        'classId': null,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await fetchStudents();
      return true;
    } catch (e, s) {
      _handleError('Gagal menambahkan siswa: $e', s, e);
      return false;
    }
  }

  Future<bool> updateStudent({ required String id, required String name, required String nis, required String email }) async {
    try {
      await _firestore.collection(_studentsCollection).doc(id).update({
        'name': name,
        'nis': nis,
        'email': email,
      });
      await fetchStudents();
      return true;
    } catch (e, s) {
      _handleError('Gagal memperbarui siswa: $e', s, e);
      return false;
    }
  }

  // -- PERBAIKAN: Merombak metode deleteStudent agar menjadi operasi atomik dan sinkron --
  Future<bool> deleteStudent(String studentId, ClassProvider classProvider) async {
    _setLoading(true);
    try {
      final studentRef = _firestore.collection(_studentsCollection).doc(studentId);
      final studentDoc = await studentRef.get();

      if (!studentDoc.exists) {
        throw Exception('Siswa tidak ditemukan.');
      }

      final studentData = studentDoc.data();
      final classId = studentData?['classId'] as String?;

      WriteBatch batch = _firestore.batch();

      // 1. Hapus referensi siswa dari kelasnya (jika ada)
      if (classId != null) {
        final classRef = _firestore.collection(_classesCollection).doc(classId);
        batch.update(classRef, {
          'studentIds': FieldValue.arrayRemove([studentId])
        });
      }

      // 2. Hapus dokumen siswa
      batch.delete(studentRef);

      // Jalankan semua operasi dalam satu transaksi
      await batch.commit();

      // 3. Refresh data di semua provider yang relevan
      await fetchStudents();
      await classProvider.fetchClasses();

      return true;
    } catch (e, s) {
      _handleError('Gagal menghapus siswa: $e', s, e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // --- HELPER INTERNAL ---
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
