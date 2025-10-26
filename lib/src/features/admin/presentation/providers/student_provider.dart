import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/student.dart';

class StudentProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionPath = 'students';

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
      final snapshot = await _firestore.collection(_collectionPath).orderBy('name').get();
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
        .collection(_collectionPath)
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
        .collection(_collectionPath)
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
      return null; // firstWhere throws if no element is found
    }
  }

  Future<bool> addStudent({ required String name, required String nis, required String email }) async {
    _setLoading(true);
    try {
      await _firestore.collection(_collectionPath).add({
        'name': name,
        'nis': nis,
        'email': email,
        'classId': null,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await fetchStudents(); // Refresh the list
      return true;
    } catch (e, s) {
      _handleError('Gagal menambahkan siswa: $e', s, e);
      _setLoading(false); // Ensure loading is stopped on error
      return false;
    }
  }

  Future<bool> updateStudent({ required String id, required String name, required String nis, required String email }) async {
    _setLoading(true);
    try {
      await _firestore.collection(_collectionPath).doc(id).update({
        'name': name,
        'nis': nis,
        'email': email,
      });
      await fetchStudents(); // Refresh the list
      return true;
    } catch (e, s) {
      _handleError('Gagal memperbarui siswa: $e', s, e);
      _setLoading(false);
      return false;
    }
  }

  Future<bool> deleteStudent(String id) async {
    _setLoading(true);
    try {
      await _firestore.collection(_collectionPath).doc(id).delete();
      await fetchStudents(); // Refresh the list
      return true;
    } catch (e, s) {
      _handleError('Gagal menghapus siswa: $e', s, e);
      _setLoading(false);
      return false;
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
