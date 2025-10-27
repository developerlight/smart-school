import 'dart:async';
import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/class.dart';
import './student_provider.dart'; // Import StudentProvider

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

  // STREAM BARU untuk realtime data kelas
  Stream<List<Class>> get classesStream {
    return _firestore
        .collection(_collectionPath)
        .orderBy('name')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Class.fromMap(doc.id, doc.data())).toList();
    }).handleError((e, s) {
      _handleError('Gagal mengambil data kelas secara real-time: $e', s, e);
      return []; // Mengembalikan list kosong jika terjadi error
    });
  }

  // --- OPERASI CRUD DASAR (tetap ada untuk kompatibilitas) ---
  Future<void> fetchClasses() async {
    if (_isLoading) return;
    _setLoading(true);
    try {
      final snapshot = await _firestore.collection(_collectionPath).orderBy('name').get();
      _classes = snapshot.docs.map((doc) => Class.fromMap(doc.id, doc.data())).toList();
      _setError(null);
    } catch (e, s) {
      _handleError('Gagal mengambil data kelas: $e', s, e);
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addClass(Class newClass) async {
    try {
      await _firestore.collection(_collectionPath).add(newClass.toMap());
      await fetchClasses(); // Refresh list manual
      return true;
    } catch (e, s) {
      _handleError('Gagal menambahkan kelas: $e', s, e);
      return false;
    }
  }

  Future<bool> updateClass(Class updatedClass) async {
    try {
      await _firestore.collection(_collectionPath).doc(updatedClass.id).update(updatedClass.toMap());
      await fetchClasses(); // Refresh list manual
      return true;
    } catch (e, s) {
      _handleError('Gagal memperbarui kelas: $e', s, e);
      return false;
    }
  }

  Future<bool> deleteClass(String classId, StudentProvider studentProvider) async {
    try {
      final classRef = _firestore.collection(_collectionPath).doc(classId);
      final classDoc = await classRef.get();
      if (!classDoc.exists) throw Exception("Kelas tidak ditemukan.");

      final studentIds = List<String>.from(classDoc.data()?['studentIds'] ?? []);
      WriteBatch batch = _firestore.batch();

      if (studentIds.isNotEmpty) {
        final studentsQuery = await _firestore.collection(_studentsCollectionPath).where(FieldPath.documentId, whereIn: studentIds).get();
        for (final studentDoc in studentsQuery.docs) {
          batch.update(studentDoc.reference, {'classId': null});
        }
      }

      batch.delete(classRef);
      await batch.commit();
      _classes.removeWhere((c) => c.id == classId);
      notifyListeners();

      await studentProvider.fetchStudents(); 
      
      return true;
    } catch (e, s) {
      _handleError('Gagal menghapus kelas: $e', s, e);
      return false;
    }
  }

  // --- MANAJEMEN SISWA DI KELAS ---
  Future<bool> addStudentsToClass(String classId, List<String> studentIds, StudentProvider studentProvider) async {
    try {
      WriteBatch batch = _firestore.batch();
      final classRef = _firestore.collection(_collectionPath).doc(classId);
      batch.update(classRef, {'studentIds': FieldValue.arrayUnion(studentIds)});
      
      for (final studentId in studentIds) {
        final studentRef = _firestore.collection(_studentsCollectionPath).doc(studentId);
        batch.update(studentRef, {'classId': classId});
      }
      
      await batch.commit();
      
      await fetchClasses();
      await studentProvider.fetchStudents();

      return true;
    } catch (e, s) {
      _handleError('Gagal menambahkan siswa ke kelas: $e', s, e);
      return false;
    }
  }

  Future<bool> removeStudentFromClass(String classId, String studentId, StudentProvider studentProvider) async {
    try {
      WriteBatch batch = _firestore.batch();
      final classRef = _firestore.collection(_collectionPath).doc(classId);
      final studentRef = _firestore.collection(_studentsCollectionPath).doc(studentId);
      
      batch.update(classRef, {'studentIds': FieldValue.arrayRemove([studentId])});
      batch.update(studentRef, {'classId': null});
      
      await batch.commit();
      
      await fetchClasses();
      await studentProvider.fetchStudents();
      
      return true;
    } catch (e, s) {
      _handleError('Gagal mengeluarkan siswa dari kelas: $e', s, e);
      return false;
    }
  }

  // --- FUNGSI PENGAMBILAN DATA SPESIFIK ---
  Class? findClassById(String id) {
    try {
      return _classes.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  Stream<Class?> getStreamedClassById(String id) {
    return _firestore.collection(_collectionPath).doc(id).snapshots().map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return Class.fromMap(snapshot.id, snapshot.data()!);
      }
      return null;
    }).handleError((e, s) {
      _handleError('Gagal mengambil data kelas secara real-time: $e', s, e);
    });
  }

  Future<Class?> getClassByHomeroomTeacher(String teacherId) async {
    try {
      final querySnapshot = await _firestore.collection(_collectionPath).where('homeroomTeacherId', isEqualTo: teacherId).limit(1).get();
      if (querySnapshot.docs.isNotEmpty) {
        final doc = querySnapshot.docs.first;
        return Class.fromMap(doc.id, doc.data());
      }
      return null;
    } catch (e, s) {
      _handleError('Gagal mengambil data kelas guru: $e', s, e);
      return null;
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
