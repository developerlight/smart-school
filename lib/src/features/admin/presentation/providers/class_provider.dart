import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/class.dart';
import '../../domain/entities/student.dart';

class ClassProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionPath = 'classes';
  final String _studentsCollectionPath = 'students';

  List<Class> _classes = [];
  bool _isLoading = false;
  String? _error;

  List<Class> get classes => _classes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Ambil semua data kelas
  Future<void> fetchClasses() async {
    if (_isLoading) return;
    _setLoading(true);
    try {
      final snapshot = await _firestore.collection(_collectionPath).orderBy('name').get();
      _classes = snapshot.docs.map((doc) => Class.fromMap(doc.id, doc.data())).toList();
      _setError(null);
    } catch (e, s) {
      final errorMessage = 'Gagal mengambil data kelas: $e';
      log(errorMessage, error: e, stackTrace: s);
      _setError(errorMessage);
    } finally {
      _setLoading(false);
    }
  }

  // Tambah kelas baru
  Future<bool> addClass(Class newClass) async {
    _setLoading(true);
    try {
      await _firestore.collection(_collectionPath).add(newClass.toMap());
      await fetchClasses();
      return true;
    } catch (e, s) {
      final errorMessage = 'Gagal menambahkan kelas: $e';
      log(errorMessage, error: e, stackTrace: s);
      _setError(errorMessage);
      _setLoading(false);
      return false;
    }
  }

  // Perbarui data kelas
  Future<bool> updateClass(Class updatedClass) async {
    _setLoading(true);
    try {
      await _firestore.collection(_collectionPath).doc(updatedClass.id).update(updatedClass.toMap());
      await fetchClasses();
      return true;
    } catch (e, s) {
      final errorMessage = 'Gagal memperbarui kelas: $e';
      log(errorMessage, error: e, stackTrace: s);
      _setError(errorMessage);
      _setLoading(false);
      return false;
    }
  }

  // --- PERBAIKAN LOGIKA DELETE ---
  Future<bool> deleteClass(String classId) async {
    _setLoading(true);
    try {
      final classRef = _firestore.collection(_collectionPath).doc(classId);
      final classDoc = await classRef.get();

      if (!classDoc.exists) {
        throw Exception("Kelas tidak ditemukan.");
      }

      final studentIds = List<String>.from(classDoc.data()?['studentIds'] ?? []);

      WriteBatch batch = _firestore.batch();

      // 1. Hapus referensi kelas dari setiap siswa
      if (studentIds.isNotEmpty) {
        final studentsQuery = await _firestore.collection(_studentsCollectionPath)
            .where(FieldPath.documentId, whereIn: studentIds)
            .get();
            
        for (final studentDoc in studentsQuery.docs) {
          batch.update(studentDoc.reference, {'classId': FieldValue.delete()});
        }
      }

      // 2. Hapus dokumen kelas itu sendiri
      batch.delete(classRef);

      await batch.commit();
      
      // Hapus kelas dari daftar lokal untuk pembaruan UI instan
      _classes.removeWhere((c) => c.id == classId);
      _setError(null);
      _setLoading(false);
      notifyListeners();

      return true;

    } catch (e, s) {
      final errorMessage = 'Gagal menghapus kelas: $e';
      log(errorMessage, error: e, stackTrace: s);
      _setError(errorMessage);
      _setLoading(false);
      return false;
    }
  }

  // --- MANAJEMEN SISWA ---
  Future<void> addStudentToClass(String classId, Student student) async {
    try {
      await _firestore.collection(_collectionPath).doc(classId).update({
        'studentIds': FieldValue.arrayUnion([student.id])
      });
      await _firestore.collection(_studentsCollectionPath).doc(student.id).update({'classId': classId});
      await fetchClasses(); // Refresh state
    } catch (e, s) {
      log('Gagal menambahkan siswa ke kelas', error: e, stackTrace: s);
      rethrow; // Lemparkan kembali agar UI bisa menangani
    }
  }

  Future<void> removeStudentFromClass(String classId, Student student) async {
    try {
      await _firestore.collection(_collectionPath).doc(classId).update({
        'studentIds': FieldValue.arrayRemove([student.id])
      });
      await _firestore.collection(_studentsCollectionPath).doc(student.id).update({'classId': FieldValue.delete()});
      await fetchClasses(); // Refresh state
    } catch (e, s) {
      log('Gagal menghapus siswa dari kelas', error: e, stackTrace: s);
      rethrow;
    }
  }

  Future<List<Student>> getUnassignedStudents() async {
    try {
      final snapshot = await _firestore.collection(_studentsCollectionPath).where('classId', isNull: true).get();
      return snapshot.docs.map((doc) => Student.fromFirestore(doc)).toList();
    } catch (e, s) {
      log('Gagal mendapatkan siswa yang belum punya kelas', error: e, stackTrace: s);
      return [];
    }
  }

  // --- HELPER INTERNAL ---
  void _setLoading(bool value) {
    if (_isLoading == value) return;
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _error = message;
  }
}
