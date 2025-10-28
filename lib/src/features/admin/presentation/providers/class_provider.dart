import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:developer';

import '../../domain/entities/class.dart';

class ClassProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionPath = 'classes';

  Stream<List<Class>> get classesStream {
    return _firestore.collection(_collectionPath).orderBy('name').snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => Class.fromFirestore(doc)).toList(),
        );
  }

  Future<String> getClassName(String? classId) async {
    if (classId == null || classId.isEmpty) {
      return 'N/A';
    }
    try {
      final doc = await _firestore.collection(_collectionPath).doc(classId).get();
      return doc.exists ? doc.data()!['name'] ?? 'Kelas tidak ditemukan' : 'Kelas tidak ditemukan';
    } catch (e) {
      return 'Error';
    }
  }

  Future<bool> addClass(String name, String teacherId) async {
    try {
      final docRef = await _firestore.collection(_collectionPath).add({
        'name': name,
        'teacherId': teacherId,
        'studentIds': [],
      });
      // Update the id field in the document
      await docRef.update({'id': docRef.id});
      return true;
    } catch (e) {
      log("Error adding class: $e");
      return false;
    }
  }

  Future<void> deleteClass(String id) async {
    await _firestore.collection(_collectionPath).doc(id).delete();
  }

  Future<bool> addStudentToClass(String classId, String studentId) async {
    try {
      final classRef = _firestore.collection(_collectionPath).doc(classId);
      final studentRef = _firestore.collection('students').doc(studentId);

      await _firestore.runTransaction((transaction) async {
        transaction.update(classRef, {
          'studentIds': FieldValue.arrayUnion([studentId])
        });
        transaction.update(studentRef, {'classId': classId});
      });
      return true;
    } catch (e) {
      log("Error adding student to class: $e");
      return false;
    }
  }

  Future<bool> removeStudentFromClass(String classId, String studentId) async {
    try {
      final classRef = _firestore.collection(_collectionPath).doc(classId);
      final studentRef = _firestore.collection('students').doc(studentId);

      await _firestore.runTransaction((transaction) async {
        transaction.update(classRef, {
          'studentIds': FieldValue.arrayRemove([studentId])
        });
        transaction.update(studentRef, {'classId': null});
      });
      return true;
    } catch (e) {
      log("Error removing student from class: $e");
      return false;
    }
  }
}
