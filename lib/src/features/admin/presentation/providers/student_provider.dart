import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/student.dart';
import './class_provider.dart';

class StudentProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final String _studentsCollection = 'students';
  final String _usersCollection = 'users';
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

  // PERBAIKAN: Menerima password
  Future<bool> addStudent({ required String name, required String nis, required String email, required String password }) async {
    _setLoading(true);
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password, // Menggunakan password dari form
      );
      User? user = userCredential.user;

      if (user == null) {
        throw Exception('Gagal membuat akun autentikasi, user tidak ditemukan.');
      }

      WriteBatch batch = _firestore.batch();

      final userDocRef = _firestore.collection(_usersCollection).doc(user.uid);
      batch.set(userDocRef, {
        'email': email,
        'role': 'student',
      });

      final studentDocRef = _firestore.collection(_studentsCollection).doc(user.uid);
      batch.set(studentDocRef, {
        'id': user.uid,
        'name': name,
        'nis': nis,
        'email': email,
        'classId': null,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();

      return true;
    } on FirebaseAuthException catch (e, s) {
      if (e.code == 'email-already-in-use') {
        _handleError('Gagal: Alamat email ini sudah terdaftar.', s, e);
      } else if (e.code == 'weak-password') {
        _handleError('Gagal: Password terlalu lemah (minimal 6 karakter).', s, e);
      } else {
        _handleError('Gagal membuat akun: ${e.message}', s, e);
      }
      return false;
    } catch (e, s) {
      _handleError('Terjadi kesalahan tak terduga: $e', s, e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateStudent({ required String id, required String name, required String nis, required String email }) async {
    try {
      await _firestore.collection(_studentsCollection).doc(id).update({
        'name': name,
        'nis': nis,
      });
      return true;
    } catch (e, s) {
      _handleError('Gagal memperbarui siswa: $e', s, e);
      return false;
    }
  }

  Future<bool> deleteStudent(String studentId, ClassProvider classProvider) async {
    _setLoading(true);
    try {
      final studentRef = _firestore.collection(_studentsCollection).doc(studentId);
      final userRef = _firestore.collection(_usersCollection).doc(studentId);

      final studentDoc = await studentRef.get();
      if (!studentDoc.exists) throw Exception('Siswa tidak ditemukan.');

      final studentData = studentDoc.data();
      final classId = studentData?['classId'] as String?;

      WriteBatch batch = _firestore.batch();

      if (classId != null) {
        final classRef = _firestore.collection(_classesCollection).doc(classId);
        batch.update(classRef, {'studentIds': FieldValue.arrayRemove([studentId])});
      }

      batch.delete(studentRef);
      batch.delete(userRef);

      await batch.commit();

      log('PENTING: Data Firestore untuk siswa $studentId telah dihapus. Harap hapus akun terkait secara manual dari Firebase Authentication Console.');

      return true;
    } catch (e, s) {
      _handleError('Gagal menghapus siswa: $e', s, e);
      return false;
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
