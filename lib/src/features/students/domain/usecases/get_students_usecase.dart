import '../entities/student.dart';
import '../repositories/student_repository.dart';

class GetStudentsUseCase {
  final StudentRepository repository;

  GetStudentsUseCase(this.repository);

  // Ini memungkinkan kelas dipanggil seperti fungsi
  Stream<List<Student>> call() {
    return repository.getStudents();
  }
}
