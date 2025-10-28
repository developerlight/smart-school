import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/class.dart';
import '../../domain/entities/academic_year.dart';
import '../../domain/entities/student.dart';
import '../../../attendance/domain/entities/attendance.dart';
import '../providers/class_provider.dart';
import '../providers/academic_year_provider.dart';
import '../providers/student_provider.dart';
import '../../../attendance/presentation/providers/attendance_provider.dart';
import '../../../../shared/widgets/empty_data.dart';
import '../../../../shared/widgets/error_data.dart';

class AdminAttendanceReportPage extends StatefulWidget {
  const AdminAttendanceReportPage({super.key});

  @override
  State<AdminAttendanceReportPage> createState() => _AdminAttendanceReportPageState();
}

class _AdminAttendanceReportPageState extends State<AdminAttendanceReportPage> {
  Class? _selectedClass;
  AcademicYear? _selectedAcademicYear;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final academicYearProvider = context.read<AcademicYearProvider>();
      academicYearProvider.fetchActiveAcademicYear().then((activeYear) {
        if (mounted) {
          setState(() {
            _selectedAcademicYear = activeYear;
          });
        }
      });
    });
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
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final classProvider = context.watch<ClassProvider>();
    final academicYearProvider = context.watch<AcademicYearProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Absensi Admin'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFilterSection(classProvider, academicYearProvider, theme),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 10),
            if (_selectedClass != null && _selectedAcademicYear != null)
              Expanded(
                child: _buildReportView(),
              )
            else
              const Expanded(
                child: Center(
                  child: Text('Silakan pilih kelas, tahun ajaran, dan tanggal untuk melihat laporan.'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection(ClassProvider classProvider, AcademicYearProvider academicYearProvider, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [Expanded(child: _buildClassDropdown(classProvider)), const SizedBox(width: 12), Expanded(child: _buildAcademicYearDropdown(academicYearProvider))]),
        const SizedBox(height: 12),
        _buildDateSelector(theme),
      ],
    );
  }

  Widget _buildClassDropdown(ClassProvider classProvider) {
    return StreamBuilder<List<Class>>(
      stream: classProvider.classesStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const CircularProgressIndicator();
        final classes = snapshot.data!;
        return DropdownButtonFormField<Class>(
          value: _selectedClass,
          decoration: const InputDecoration(labelText: 'Pilih Kelas', border: OutlineInputBorder()),
          items: classes.map((c) => DropdownMenuItem(value: c, child: Text(c.name))).toList(),
          onChanged: (value) => setState(() => _selectedClass = value),
        );
      },
    );
  }

  Widget _buildAcademicYearDropdown(AcademicYearProvider academicYearProvider) {
    return StreamBuilder<List<AcademicYear>>(
      stream: academicYearProvider.academicYearsStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final years = snapshot.data!;
        if (_selectedAcademicYear == null && academicYearProvider.activeAcademicYear != null) {
          _selectedAcademicYear = academicYearProvider.activeAcademicYear;
        }
        return DropdownButtonFormField<AcademicYear>(
          value: _selectedAcademicYear,
          decoration: const InputDecoration(labelText: 'Tahun Ajaran', border: OutlineInputBorder()),
          items: years.map((y) => DropdownMenuItem(value: y, child: Text(y.name))).toList(),
          onChanged: (value) => setState(() => _selectedAcademicYear = value),
        );
      },
    );
  }

  Widget _buildDateSelector(ThemeData theme) {
    return Row(
      children: [
        const Icon(Icons.calendar_today, color: Colors.grey),
        const SizedBox(width: 15),
        Text(DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(_selectedDate), style: theme.textTheme.titleMedium),
        const Spacer(),
        TextButton(
          onPressed: () => _selectDate(context),
          child: const Text('Ubah Tanggal'),
        ),
      ],
    );
  }

  Widget _buildReportView() {
    final studentProvider = context.read<StudentProvider>();
    final attendanceProvider = context.read<AttendanceProvider>();
    return StreamBuilder<List<Student>>(
      stream: studentProvider.getStudentsByClassId(_selectedClass!.id),
      builder: (context, studentSnapshot) {
        if (studentSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (studentSnapshot.hasError) {
          return ErrorData(message: 'Gagal memuat siswa: ${studentSnapshot.error}');
        }
        if (!studentSnapshot.hasData || studentSnapshot.data!.isEmpty) {
          return const EmptyData(message: 'Tidak ada siswa di kelas ini.');
        }
        final students = studentSnapshot.data!;

        return FutureBuilder<Map<String, Attendance>>(
          future: attendanceProvider.getAttendancesForClass(_selectedClass!.id, _selectedDate, _selectedAcademicYear!.id),
          builder: (context, attendanceSnapshot) {
            if (attendanceSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (attendanceSnapshot.hasError) {
              return ErrorData(message: 'Gagal memuat absensi: ${attendanceSnapshot.error}');
            }

            final attendanceMap = attendanceSnapshot.data ?? {};

            return ListView.builder(
              itemCount: students.length,
              itemBuilder: (context, index) {
                final student = students[index];
                final attendance = attendanceMap[student.id];
                final status = attendance?.status;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8.0),
                  child: ListTile(
                    leading: CircleAvatar(child: Text(student.name.substring(0, 1))),
                    title: Text(student.name),
                    trailing: Text(
                      status?.displayName ?? 'Belum Absen',
                      style: TextStyle(
                        color: status?.color ?? Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
