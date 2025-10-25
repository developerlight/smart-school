import 'package:equatable/equatable.dart';

class Teacher extends Equatable {
  final String id;
  final String name;
  final String nik;
  final String email;

  const Teacher({
    required this.id,
    required this.name,
    required this.nik, // Nomor Induk Kependudukan untuk guru
    required this.email,
  });

  @override
  List<Object?> get props => [id, name, nik, email];
}
