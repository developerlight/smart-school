import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../domain/entities/class.dart';
import '../providers/class_provider.dart';
import '../../domain/entities/schedule.dart';
import '../providers/schedule_provider.dart';
import '../../../../shared/widgets/empty_data.dart';
import '../../../../shared/widgets/error_data.dart';
import '../widgets/schedule_detail_tile.dart';
import 'schedule_form_page.dart'; // 1. Impor halaman form

class ScheduleManagementPage extends StatefulWidget {
  const ScheduleManagementPage({super.key});

  @override
  State<ScheduleManagementPage> createState() => _ScheduleManagementPageState();
}

class _ScheduleManagementPageState extends State<ScheduleManagementPage> {
  Class? _selectedClass;

  void _navigate_to_form({ClassSchedule? schedule}) {
    if (_selectedClass == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ScheduleFormPage(
          selectedClass: _selectedClass!,
          schedule: schedule, // null for add, non-null for edit
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final classProvider = context.watch<ClassProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Jadwal Pelajaran'),
      ),
      body: Column(
        children: [
          _buildClassSelector(classProvider),
          if (_selectedClass != null)
            Expanded(child: _buildScheduleView(context, _selectedClass!)),
          if (_selectedClass == null)
            const Expanded(
              child: Center(
                child: EmptyData(message: 'Silakan pilih kelas terlebih dahulu untuk melihat jadwal.'),
              ),
            ),
        ],
      ),
      floatingActionButton: _selectedClass != null
          ? FloatingActionButton(
              onPressed: _navigate_to_form, // 2. Panggil fungsi navigasi
              tooltip: 'Tambah Jadwal',
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildClassSelector(ClassProvider classProvider) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: StreamBuilder<List<Class>>(
        stream: classProvider.classesStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Text('Tidak ada data kelas ditemukan.');
          }

          final classes = snapshot.data!;
          classes.sort((a, b) => a.name.compareTo(b.name));
          
          return DropdownButtonFormField<Class>(
            value: _selectedClass,
            hint: const Text('Pilih Kelas'),
            isExpanded: true,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.class_),
            ),
            items: classes.map((c) {
              return DropdownMenuItem<Class>(
                value: c,
                child: Text(c.name),
              );
            }).toList(),
            onChanged: (Class? newValue) {
              setState(() {
                _selectedClass = newValue;
              });
            },
          );
        },
      ),
    );
  }

  Widget _buildScheduleView(BuildContext context, Class selectedClass) {
    final scheduleProvider = context.watch<ScheduleProvider>();
    final Map<String, List<ClassSchedule>> groupedSchedules = {};

    return StreamBuilder<List<ClassSchedule>>(
      stream: scheduleProvider.getSchedulesStream(selectedClass.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return ErrorData(message: snapshot.error.toString());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const EmptyData(message: 'Belum ada jadwal untuk kelas ini. Tekan tombol + untuk menambahkan.');
        }

        final schedules = snapshot.data!;
        
        groupedSchedules.clear();
        for (var schedule in schedules) {
          (groupedSchedules[schedule.day] ??= []).add(schedule);
        }

        groupedSchedules.forEach((day, scheduleList) {
          scheduleList.sort((a, b) => a.startTime.compareTo(b.startTime));
        });

        final sortedDays = groupedSchedules.keys.toList()..sort((a, b) => _dayOfWeek(a).compareTo(_dayOfWeek(b)));

        return AnimationLimiter(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            itemCount: sortedDays.length,
            itemBuilder: (context, index) {
              final day = sortedDays[index];
              final daySchedules = groupedSchedules[day]!;
              return AnimationConfiguration.staggeredList(
                position: index,
                duration: const Duration(milliseconds: 375),
                child: SlideAnimation(
                  verticalOffset: 50.0,
                  child: FadeInAnimation(
                    child: _buildDayCard(context, day, daySchedules, scheduleProvider),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
  
  int _dayOfWeek(String day) {
    switch (day.toLowerCase()) {
      case 'senin': return 1;
      case 'selasa': return 2;
      case 'rabu': return 3;
      case 'kamis': return 4;
      case 'jumat': return 5;
      case 'sabtu': return 6;
      case 'minggu': return 7;
      default: return 8;
    }
  }

  Widget _buildDayCard(BuildContext context, String day, List<ClassSchedule> schedules, ScheduleProvider provider) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 24.0),
      elevation: 4.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(day, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          ),
          const Divider(height: 1, thickness: 1),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: schedules.length,
            itemBuilder: (context, index) {
              final schedule = schedules[index];
              return ScheduleDetailTile(
                schedule: schedule,
                onEdit: () => _navigate_to_form(schedule: schedule), // 3. Panggil navigasi dengan data
                onDelete: () => _confirmDelete(context, schedule, provider),
              );
            },
            separatorBuilder: (context, index) => const Divider(height: 1, indent: 16, endIndent: 16),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, ClassSchedule schedule, ScheduleProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: const Text('Anda yakin ingin menghapus jadwal ini?'),
        actions: [
          TextButton(
            child: const Text('Batal'),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          FilledButton(
            child: const Text('Hapus'),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await provider.deleteSchedule(schedule.id);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
          ),
        ],
      ),
    );
  }
}
