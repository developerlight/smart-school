import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/subject.dart';

class SubjectProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionPath = 'subjects';

  List<Subject> _subjects = [];
  List<Subject> get subjects => _subjects;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  // Stream untuk mendapatkan data mata pelajaran secara real-time
  Stream<List<Subject>> get subjectsStream {
    return _firestore.collection(_collectionPath).orderBy('name').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Subject.fromFirestore(doc)).toList();
    }).handleError((error) {
      _error = 'Gagal memuat data: $error';
      notifyListeners();
    });
  }

  // Stream untuk mendapatkan jumlah mata pelajaran secara real-time
  Stream<int> get subjectsCountStream => subjectsStream.map((list) => list.length);

  // Menambah mata pelajaran baru
  Future<bool> addSubject({required String name}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Cek duplikasi nama (case-insensitive)
      final querySnapshot = await _firestore
          .collection(_collectionPath)
          .where('name', isEqualTo: name.trim())
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        _error = 'Mata pelajaran dengan nama "$name" sudah ada.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      await _firestore.collection(_collectionPath).add({'name': name.trim()});
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Terjadi kesalahan saat menambah data: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Memperbarui mata pelajaran
  Future<bool> updateSubject({required String id, required String newName}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Cek duplikasi (kecuali untuk dokumen saat ini)
      final querySnapshot = await _firestore
          .collection(_collectionPath)
          .where('name', isEqualTo: newName.trim())
          .get();

      if (querySnapshot.docs.any((doc) => doc.id != id)) {
        _error = 'Mata pelajaran lain dengan nama "$newName" sudah ada.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      await _firestore.collection(_collectionPath).doc(id).update({'name': newName.trim()});
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Terjadi kesalahan saat memperbarui data: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Menghapus mata pelajaran
  Future<bool> deleteSubject(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Di masa depan, tambahkan validasi di sini.
      // Misalnya: jangan biarkan hapus jika mata pelajaran ini terikat pada jadwal.

      await _firestore.collection(_collectionPath).doc(id).delete();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Terjadi kesalahan saat menghapus data: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
