import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/teacher.dart';

class TeacherProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final String _collectionPath = 'teachers';
  final String _usersCollectionPath = 'users';

  bool _isLoading = false;
  List<Teacher> _teachers = [];
  String? _error;

  bool get isLoading => _isLoading;
  List<Teacher> get teachers => _teachers;
  String? get error => _error;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }

  // Mengambil data guru dari Firestore
  Future<void> fetchTeachers() async {
    _setLoading(true);
    try {
      final snapshot = await _firestore.collection(_collectionPath).get();
      _teachers = snapshot.docs.map((doc) => Teacher.fromFirestore(doc)).toList();
      _clearError();
    } catch (e) {
      _error = 'Gagal mengambil data guru: $e';
      if (kDebugMode) {
        print(_error);
      }
    } finally {
      _setLoading(false);
    }
  }

  // Menambah guru baru ke Firebase
  Future<bool> addTeacher({
    required String name,
    required String nik,
    required String email,
    required String password, // Diperlukan untuk membuat akun auth
  }) async {
    _setLoading(true);
    try {
      // 1. Buat akun di Firebase Authentication
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      String uid = userCredential.user!.uid;

      // 2. Buat dokumen di koleksi 'users' dengan role 'teacher'
      await _firestore.collection(_usersCollectionPath).doc(uid).set({
        'uid': uid,
        'email': email,
        'role': 'teacher',
        'name': name, // Simpan nama juga di sini untuk referensi
      });

      // 3. Buat dokumen di koleksi 'teachers'
      final newTeacher = Teacher(id: uid, name: name, nik: nik, email: email);
      await _firestore.collection(_collectionPath).doc(uid).set(newTeacher.toFirestore());

      // 4. Tambahkan ke state lokal & perbarui UI
      _teachers.add(newTeacher);
      _clearError();
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = 'Gagal membuat akun guru: ${e.message}';
    } catch (e) {
      _error = 'Terjadi kesalahan: $e';
    }
    
    if (kDebugMode) {
      print(_error);
    }
    _setLoading(false);
    return false;
  }

  // Memperbarui data guru di Firestore
  Future<bool> updateTeacher(Teacher teacher) async {
    _setLoading(true);
    try {
      await _firestore.collection(_collectionPath).doc(teacher.id).update(teacher.toFirestore());
      
      // Perbarui juga nama di koleksi 'users' jika berubah
      await _firestore.collection(_usersCollectionPath).doc(teacher.id).update({'name': teacher.name});

      final index = _teachers.indexWhere((t) => t.id == teacher.id);
      if (index != -1) {
        _teachers[index] = teacher;
      }
      _clearError();
      _setLoading(false);
      return true;
    } catch (e) {
      _error = 'Gagal memperbarui data guru: $e';
      if (kDebugMode) {
        print(_error);
      }
      _setLoading(false);
      return false;
    }
  }

  // Menghapus data guru dari Firebase
  Future<bool> deleteTeacher(String teacherId) async {
    _setLoading(true);
    try {
      // PENTING: Menghapus user dari Authentication adalah operasi sensitif
      // dan memerlukan autentikasi ulang. Untuk saat ini, kita hanya hapus data dari Firestore.
      // Implementasi penghapusan akun auth bisa ditambahkan di masa depan dengan alur yang aman.

      // 1. Hapus dokumen dari koleksi 'teachers'
      await _firestore.collection(_collectionPath).doc(teacherId).delete();

      // 2. Hapus dokumen dari koleksi 'users'
      await _firestore.collection(_usersCollectionPath).doc(teacherId).delete();

      _teachers.removeWhere((t) => t.id == teacherId);
      _clearError();
      _setLoading(false);
      return true;
    } catch (e) {
      _error = 'Gagal menghapus guru: $e';
      if (kDebugMode) {
        print(_error);
      }
      _setLoading(false);
      return false;
    }
  }
}
