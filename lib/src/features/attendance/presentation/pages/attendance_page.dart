import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../admin/domain/entities/student.dart';
import '../../../admin/domain/entities/class.dart';
import '../../../admin/presentation/providers/student_provider.dart';
import '../../domain/entities/attendance.dart';
import '../../domain/entities/attendance_status.dart';
import '../providers/attendance_provider.dart';

class AttendancePage extends StatefulWidget {
  final Class selectedClass;
  final String academicYearId;

  const AttendancePage({
    super.key, 
    required this.selectedClass,
    required this.academicYearId,
  });

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  DateTime _selectedDate = DateTime.now();
  Map<String, AttendanceStatus> _tempStatus = {};

  @override
  void initState() {
    super.initState();
    _loadExistingAttendance();
  }

  void _loadExistingAttendance() async {
    final provider = context.read<AttendanceProvider>();
    final existingRecords = await provider.getAttendancesForClass(
      widget.selectedClass.id,
      _selectedDate,
      widget.academicYearId,
    );
    setState(() {
      _tempStatus = existingRecords.map((key, value) => MapEntry(key, value.status));
    });
  }

  @override
  Widget build(BuildContext context) {
    final studentProvider = context.read<StudentProvider>();
    final attendanceProvider = context.read<AttendanceProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Absensi Kelas ${widget.selectedClass.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () => _selectDate(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(_selectedDate),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Student>>(
              stream: studentProvider.getStudentsByClassId(widget.selectedClass.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Tidak ada siswa di kelas ini.'));
                }
                final students = snapshot.data!;
                return ListView.builder(
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final student = students[index];
                    return _buildStudentAttendanceCard(student);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _saveAttendance(attendanceProvider),
        label: const Text('Simpan Absensi'),
        icon: const Icon(Icons.save),
      ),
    );
  }

  Widget _buildStudentAttendanceCard(Student student) {
    final status = _tempStatus[student.id] ?? AttendanceStatus.hadir;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      child: ListTile(
        title: Text(student.name),
        trailing: DropdownButton<AttendanceStatus>(
          value: status,
          items: AttendanceStatus.values.map((s) {
            return DropdownMenuItem(
              value: s,
              child: Text(s.displayName, style: TextStyle(color: s.color)),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _tempStatus[student.id] = value;
              });
            }
          },
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _loadExistingAttendance(); // Muat ulang data saat tanggal berubah
      });
    }
  }

  void _saveAttendance(AttendanceProvider provider) {
    final students = context.read<StudentProvider>().studentsInClass;
    final records = students.map((student) {
      return Attendance(
        id: 'temporary-id', // ID akan dibuat oleh Firestore
        studentId: student.id,
        classId: widget.selectedClass.id,
        academicYearId: widget.academicYearId,
        date: _selectedDate,
        status: _tempStatus[student.id] ?? AttendanceStatus.hadir,
        teacherId: 'TODO', // Dapatkan ID guru yang login
        subjectId: 'TODO', // Jika ada, tambahkan pilihan mata pelajaran
      );
    }).toList();

    provider.saveAttendances(records).then((success) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Absensi berhasil disimpan.'), backgroundColor: Colors.green),
        );
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.error ?? 'Gagal menyimpan absensi.'), backgroundColor: Colors.red),
        );
      }
    });
  }
}
