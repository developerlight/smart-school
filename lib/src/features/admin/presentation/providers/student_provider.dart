import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/student.dart';

class StudentProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Student> _students = [];
  List<Student> get students => _students;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> fetchStudents() async {
    if (_isLoading) return;
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _firestore.collection('students').orderBy('name').get();
      _students = snapshot.docs.map((doc) => Student.fromFirestore(doc)).toList();
    } catch (e, s) {
      log("Error fetching students", error: e, stackTrace: s);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Helper untuk mencari siswa berdasarkan nama
  Student? findStudentByName(String? name) {
    if (name == null || _students.isEmpty) return null;
    try {
      return _students.firstWhere((student) => student.name.toLowerCase() == name.toLowerCase());
    } catch (e) {
      // firstWhere akan error jika tidak ada yang ditemukan, jadi kita tangani di sini
      return null;
    }
  }

  Future<void> addStudent({
    required String name,
    required String nis,
    required String email,
    required String studentClass,
  }) async {
    try {
      await _firestore.collection('students').add({
        'name': name,
        'nis': nis,
        'email': email,
        'studentClass': studentClass,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await fetchStudents();
    } catch (e, s) {
      log("Error adding student", error: e, stackTrace:s);
      rethrow;
    }
  }

  Future<void> updateStudent({
    required String id,
    required String name,
    required String nis,
    required String email,
    required String studentClass,
  }) async {
    try {
      await _firestore.collection('students').doc(id).update({
        'name': name,
        'nis': nis,
        'email': email,
        'studentClass': studentClass,
      });
      await fetchStudents();
    } catch (e, s) {
      log("Error updating student", error: e, stackTrace: s);
      rethrow;
    }
  }

  Future<void> deleteStudent(String id) async {
    try {
      await _firestore.collection('students').doc(id).delete();
      await fetchStudents();
    } catch (e, s) {
      log("Error deleting student", error: e, stackTrace: s);
      rethrow;
    }
  }
}
