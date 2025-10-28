import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/academic_year.dart';
import '../providers/academic_year_provider.dart';
import '../providers/schedule_provider.dart';
import 'schedule_form_page.dart';
import '../../domain/entities/schedule.dart';
import '../../../../shared/widgets/empty_data.dart';
import '../../../../shared/widgets/error_data.dart';

class ScheduleManagementPage extends StatefulWidget {
  const ScheduleManagementPage({super.key});

  @override
  State<ScheduleManagementPage> createState() => _ScheduleManagementPageState();
}

class _ScheduleManagementPageState extends State<ScheduleManagementPage> {
  String? _selectedAcademicYearId;
  String? _selectedDay;
  final List<String> _days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final academicYearProvider = context.read<AcademicYearProvider>();
    academicYearProvider.fetchActiveAcademicYear().then((activeYear) {
      if (mounted && activeYear != null) {
        setState(() {
          _selectedAcademicYearId = activeYear.id;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Jadwal Pelajaran'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildAcademicYearDropdown(),
                const SizedBox(height: 10),
                _buildDayDropdown(),
              ],
            ),
          ),
          Expanded(child: _buildScheduleList()),
        ],
      ),
      floatingActionButton: _selectedAcademicYearId != null
          ? FloatingActionButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => ScheduleFormPage(academicYearId: _selectedAcademicYearId!),
                  ),
                );
              },
              tooltip: 'Tambah Jadwal',
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildAcademicYearDropdown() {
    return StreamBuilder<List<AcademicYear>>(
      stream: context.read<AcademicYearProvider>().academicYearsStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Text('Memuat tahun ajaran...');
        }
        final years = snapshot.data!;
        if (_selectedAcademicYearId != null && !years.any((y) => y.id == _selectedAcademicYearId)) {
          _selectedAcademicYearId = null;
        }
        return DropdownButtonFormField<String>(
          hint: const Text('Pilih Tahun Ajaran'),
          items: years.map((year) => DropdownMenuItem(value: year.id, child: Text(year.name))).toList(),
          onChanged: (value) => setState(() => _selectedAcademicYearId = value),
          value: _selectedAcademicYearId,
        );
      },
    );
  }

  Widget _buildDayDropdown() {
    return DropdownButtonFormField<String>(
      hint: const Text('Pilih Hari'),
      items: _days.map((day) => DropdownMenuItem(value: day, child: Text(day))).toList(),
      onChanged: (value) => setState(() => _selectedDay = value),
      value: _selectedDay,
    );
  }

  Widget _buildScheduleList() {
    if (_selectedAcademicYearId == null) {
      return const Center(child: Text('Silakan pilih tahun ajaran untuk melihat jadwal.'));
    }

    final scheduleProvider = context.watch<ScheduleProvider>();
    return StreamBuilder<List<Schedule>>(
      stream: scheduleProvider.getSchedulesStream(_selectedAcademicYearId!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return ErrorData(message: snapshot.error.toString());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const EmptyData(message: 'Tidak ada jadwal untuk tahun ajaran ini.');
        }
        var schedules = snapshot.data!;
        if (_selectedDay != null) {
          schedules = schedules.where((s) => s.day == _selectedDay).toList();
        }
         if (schedules.isEmpty) {
          return const EmptyData(message: 'Tidak ada jadwal untuk hari yang dipilih.');
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: schedules.length,
          itemBuilder: (context, index) {
            final schedule = schedules[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text('${schedule.subjectName} - ${schedule.className}'),
                subtitle: Text('${schedule.teacherName} | ${schedule.startTime} - ${schedule.endTime}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => ScheduleFormPage(academicYearId: _selectedAcademicYearId!, schedule: schedule),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => _confirmDelete(context, schedule.id),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, String scheduleId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: const Text('Anda yakin ingin menghapus jadwal ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              context.read<ScheduleProvider>().deleteSchedule(scheduleId);
              Navigator.of(ctx).pop();
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
