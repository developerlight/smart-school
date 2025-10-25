import '../entities/student.dart';

// Kontrak abstrak untuk data siswa
abstract class StudentRepository {
  // Mengambil stream dari daftar siswa
  Stream<List<Student>> getStudents();

  // Di masa depan kita bisa menambahkan:
  // Future<void> addStudent(Student student);
  // Future<void> updateStudent(Student student);
  // Future<void> deleteStudent(String studentId);
}
