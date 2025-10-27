import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/academic_year.dart';

class AcademicYearProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionPath = 'academicYears';

  Stream<List<AcademicYear>> get academicYearsStream {
    return _firestore.collection(_collectionPath).orderBy('name', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => AcademicYear.fromFirestore(doc)).toList();
    });
  }

  Stream<int> get academicYearsCountStream => academicYearsStream.map((list) => list.length);

  Future<bool> addAcademicYear({required String name}) async {
    try {
      // Validasi sederhana untuk format tahun ajaran, misalnya "2023/2024"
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

      // 1. Dapatkan semua dokumen
      final querySnapshot = await collection.get();

      // 2. Deaktivasi semua tahun ajaran yang saat ini mungkin aktif
      for (var doc in querySnapshot.docs) {
        if (doc.id != newActiveYearId && doc.data()['isActive'] == true) {
          batch.update(doc.reference, {'isActive': false});
        }
      }

      // 3. Aktivasi tahun ajaran yang baru
      final newActiveRef = collection.doc(newActiveYearId);
      batch.update(newActiveRef, {'isActive': true});

      // 4. Commit batch write
      await batch.commit();
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}
