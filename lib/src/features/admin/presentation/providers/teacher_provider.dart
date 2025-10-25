import 'package:flutter/foundation.dart';
import 'dart:math';

import '../../domain/entities/teacher.dart';

class TeacherProvider with ChangeNotifier {
  bool _isLoading = false;
  List<Teacher> _teachers = [];

  bool get isLoading => _isLoading;
  List<Teacher> get teachers => _teachers;

  // Data dummy awal
  final List<Teacher> _dummyTeachers = [
    const Teacher(id: 'T001', name: 'Budi Santoso', nik: '1234567890123456', email: 'budi.s@school.com'),
    const Teacher(id: 'T002', name: 'Anisa Pujiastuti', nik: '2345678901234567', email: 'anisa.p@school.com'),
    const Teacher(id: 'T003', name: 'Cahya Gumilang', nik: '3456789012345678', email: 'cahya.g@school.com'),
  ];

  TeacherProvider() {
    _teachers = List.from(_dummyTeachers);
  }

  // Mengambil data guru (simulasi delay jaringan)
  Future<void> fetchTeachers() async {
    _setLoading(true);
    await Future.delayed(const Duration(seconds: 1)); // Simulasi loading
    // Dalam aplikasi nyata, data diambil dari Firestore di sini
    _teachers = List.from(_dummyTeachers);
    _setLoading(false);
  }

  // Menambah guru baru
  Future<void> addTeacher({
    required String name,
    required String nik,
    required String email,
  }) async {
    _setLoading(true);
    await Future.delayed(const Duration(milliseconds: 500));
    final newTeacher = Teacher(
      id: 'T${Random().nextInt(999).toString().padLeft(3, '0')}', // ID acak sederhana
      name: name,
      nik: nik,
      email: email,
    );
    _dummyTeachers.add(newTeacher);
    _teachers.add(newTeacher);
    _setLoading(false);
  }

  // Memperbarui data guru
  Future<void> updateTeacher({
    required String id,
    required String name,
    required String nik,
    required String email,
  }) async {
    _setLoading(true);
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _teachers.indexWhere((t) => t.id == id);
    if (index != -1) {
      final updatedTeacher = Teacher(id: id, name: name, nik: nik, email: email);
      _teachers[index] = updatedTeacher;
      // Juga perbarui di dummy list
      final dummyIndex = _dummyTeachers.indexWhere((t) => t.id == id);
      if(dummyIndex != -1) _dummyTeachers[dummyIndex] = updatedTeacher;
    }
    _setLoading(false);
  }

  // Menghapus data guru
  Future<void> deleteTeacher(String id) async {
    _setLoading(true);
    await Future.delayed(const Duration(milliseconds: 300));
    _teachers.removeWhere((t) => t.id == id);
    _dummyTeachers.removeWhere((t) => t.id == id);
    _setLoading(false);
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}
