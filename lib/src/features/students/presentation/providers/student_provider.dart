import 'package:flutter/material.dart';

import '../../data/repositories/student_repository_impl.dart';
import '../../domain/entities/student.dart';
import '../../domain/usecases/get_students_usecase.dart';

class StudentProvider with ChangeNotifier {
  final GetStudentsUseCase _getStudentsUseCase;

  // State
  Stream<List<Student>>? _studentsStream;
  Stream<List<Student>>? get studentsStream => _studentsStream;

  StudentProvider() : _getStudentsUseCase = GetStudentsUseCase(StudentRepositoryImpl()) {
    fetchStudents();
  }

  void fetchStudents() {
    _studentsStream = _getStudentsUseCase();
    notifyListeners();
  }
}
