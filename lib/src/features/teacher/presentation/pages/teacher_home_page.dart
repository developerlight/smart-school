import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/error_data.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../../../admin/domain/entities/academic_year.dart';
import '../../../admin/domain/entities/schedule.dart';
import '../../../admin/presentation/providers/academic_year_provider.dart';
import '../../../admin/presentation/providers/schedule_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../widgets/schedule_card.dart';

class TeacherHomePage extends StatefulWidget {
  const TeacherHomePage({super.key});

  @override
  State<TeacherHomePage> createState() => _TeacherHomePageState();
}

class _TeacherHomePageState extends State<TeacherHomePage> {
  DateTime _selectedDate = DateTime.now();
  Future<Map<String, dynamic>>? _scheduleFuture;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSchedules();
    });
  }

  void _loadSchedules() {
    // Mengamankan context sebelum pemanggilan async
    if (!mounted) return;
    final authProvider = context.read<AuthProvider>();
    final academicYearProvider = context.read<AcademicYearProvider>();
    final scheduleProvider = context.read<ScheduleProvider>();

    setState(() {
      _scheduleFuture = _fetchScheduleData(authProvider, academicYearProvider, scheduleProvider);
    });
  }

  Future<Map<String, dynamic>> _fetchScheduleData(
    AuthProvider authProvider,
    AcademicYearProvider academicYearProvider,
    ScheduleProvider scheduleProvider,
  ) async {
    try {
      final user = authProvider.user;
      // --- PERBAIKAN KRITIS: Menggunakan perbandingan String untuk role ---
      if (user == null || user.role != 'teacher' || user.uid.isEmpty) {
        throw Exception('Sesi tidak valid atau Anda bukan guru. Silakan login kembali.');
      }

      final AcademicYear? activeYear = await academicYearProvider.fetchActiveAcademicYear();
      if (activeYear == null) {
        throw Exception('Tidak ada tahun ajaran yang aktif.');
      }

      final schedules = await scheduleProvider.getSchedulesForTeacher(
        teacherId: user.uid,
        day: DateFormat('EEEE', 'id_ID').format(_selectedDate),
        academicYearId: activeYear.id,
      );
      
      schedules.sort((a, b) => a.startTime.compareTo(b.startTime));

      return {
        'schedules': schedules,
        'activeYear': activeYear,
      };
    } catch (e) {
      return Future.error(e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _loadSchedules();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Mengajar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            tooltip: 'Logout',
            onPressed: () => authProvider.logout(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          _buildDatePicker(context, theme),
          Expanded(
            child: FutureBuilder<Map<String, dynamic>>(
              future: _scheduleFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingIndicator(text: 'Memuat jadwal...');
                }

                if (snapshot.hasError) {
                  return ErrorData(
                    message: snapshot.error.toString(),
                    onRetry: _loadSchedules,
                  );
                }

                if (!snapshot.hasData || (snapshot.data!['schedules'] as List<Schedule>).isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.calendar_today_outlined,
                    message: 'Tidak Ada Jadwal Mengajar',
                    details: 'Tidak ada jadwal mengajar untuk Anda pada hari yang dipilih.',
                  );
                }

                final schedules = snapshot.data!['schedules'] as List<Schedule>;
                final activeYear = snapshot.data!['activeYear'] as AcademicYear;

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: schedules.length,
                  itemBuilder: (context, index) {
                    final schedule = schedules[index];
                    return ScheduleCard(
                      schedule: schedule,
                      activeYear: activeYear,
                      selectedDate: _selectedDate,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker(BuildContext context, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _selectDate(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_today, color: theme.colorScheme.primary),
                    const SizedBox(width: 16),
                    Text(
                      DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(_selectedDate),
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
