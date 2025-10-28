import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/subject.dart';

class SubjectProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionPath = 'subjects';

  List<Subject> _subjects = [];
  bool _isLoading = false;
  String? _error;

  List<Subject> get subjects => _subjects;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchSubjects() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final snapshot = await _firestore.collection(_collectionPath).orderBy('name').get();
      _subjects = snapshot.docs.map((doc) => Subject.fromFirestore(doc)).toList();
    } catch (e) {
      _error = "Gagal memuat mata pelajaran: $e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addSubject(String name) async {
    if (name.isEmpty) return;
    _isLoading = true;
    notifyListeners();

    try {
      // Check for duplicates (case-insensitive)
      final querySnapshot = await _firestore
          .collection(_collectionPath)
          .where('name', isEqualTo: name.toLowerCase())
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        _error = "Mata pelajaran \"$name\" sudah ada.";
      } else {
        DocumentReference docRef = await _firestore.collection(_collectionPath).add({
          'name': name,
          'normalizedName': name.toLowerCase(), // for case-insensitive checks
        });
        // Add the new subject with the Firestore-generated ID to the local list
        _subjects.add(Subject(id: docRef.id, name: name));
        _subjects.sort((a, b) => a.name.compareTo(b.name));
        _error = null;
      }
    } catch (e) {
      _error = "Gagal menambahkan mata pelajaran: $e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteSubject(String id) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _firestore.collection(_collectionPath).doc(id).delete();
      _subjects.removeWhere((subject) => subject.id == id);
      _error = null;
    } catch (e) {
      _error = "Gagal menghapus mata pelajaran: $e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
