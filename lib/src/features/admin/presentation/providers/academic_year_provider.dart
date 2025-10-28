import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:developer';

import '../../domain/entities/academic_year.dart';

class AcademicYearProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionPath = 'academicYears';

  AcademicYear? _activeAcademicYear;
  AcademicYear? get activeAcademicYear => _activeAcademicYear;

  Stream<List<AcademicYear>> get academicYearsStream {
    return _firestore.collection(_collectionPath).orderBy('name', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => AcademicYear.fromFirestore(doc)).toList();
    });
  }

  Stream<int> get academicYearsCountStream => academicYearsStream.map((list) => list.length);

  Future<AcademicYear?> fetchActiveAcademicYear() async {
    try {
      final snapshot = await _firestore
          .collection(_collectionPath)
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        _activeAcademicYear = AcademicYear.fromFirestore(snapshot.docs.first);
        notifyListeners();
        return _activeAcademicYear;
      } else {
        _activeAcademicYear = null;
        notifyListeners();
        return null;
      }
    } catch (e, s) {
      log('Error fetching active academic year: $e', stackTrace: s, error: e);
      _activeAcademicYear = null;
      notifyListeners();
      return null;
    }
  }

  Future<bool> addAcademicYear({required String name}) async {
    try {
      if (!RegExp(r'^\d{4}/\d{4}$').hasMatch(name)) {
        return false;
      }
      await _firestore.collection(_collectionPath).add({'name': name, 'isActive': false});
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> deleteAcademicYear(String id) async {
    await _firestore.collection(_collectionPath).doc(id).delete();
  }

  Future<bool> setActiveYear(String newActiveYearId) async {
    try {
      final batch = _firestore.batch();
      final collection = _firestore.collection(_collectionPath);

      final querySnapshot = await collection.get();

      for (var doc in querySnapshot.docs) {
        if (doc.id != newActiveYearId && doc.data()['isActive'] == true) {
          batch.update(doc.reference, {'isActive': false});
        }
      }

      final newActiveRef = collection.doc(newActiveYearId);
      batch.update(newActiveRef, {'isActive': true});

      await batch.commit();
      // Setelah mengubah tahun aktif, panggil fetch lagi untuk memperbarui state
      await fetchActiveAcademicYear(); 
      return true;
    } catch (e) {
      return false;
    }
  }
}
