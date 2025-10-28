import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/student_provider.dart';
import '../providers/teacher_provider.dart';
import '../providers/class_provider.dart';
import '../providers/subject_provider.dart';
import '../providers/academic_year_provider.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  late Future<void> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = _fetchAllData();
  }

  Future<void> _fetchAllData() async {
    // Dapatkan instance provider tanpa listen untuk pemanggilan data awal
    final studentProvider = context.read<StudentProvider>();
    final teacherProvider = context.read<TeacherProvider>();
    final classProvider = context.read<ClassProvider>();

    await Future.wait([
      studentProvider.fetchStudents(),
      teacherProvider.fetchTeachers(),
      classProvider.fetchClasses(),
    ]);
  }

  void _refreshData() {
    setState(() {
      _dataFuture = _fetchAllData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Daftar menu yang ditampilkan di dasbor admin
    final List<Map<String, dynamic>> menuItems = [
      {'icon': Icons.people_alt_outlined, 'label': 'Manajemen Siswa', 'route': '/admin/manage-students'},
      {'icon': Icons.school_outlined, 'label': 'Manajemen Guru', 'route': '/admin/manage-teachers'},
      {'icon': Icons.class_outlined, 'label': 'Manajemen Kelas', 'route': '/admin/manage-classes'},
      {'icon': Icons.book_outlined, 'label': 'Mata Pelajaran', 'route': '/admin/manage-subjects'},
      {'icon': Icons.calendar_today_outlined, 'label': 'Tahun Ajaran', 'route': '/admin/manage-academic-years'},
      {'icon': Icons.schedule_outlined, 'label': 'Manajemen Jadwal', 'route': '/admin/manage-schedules'},
      // PERUBAHAN: Menu laporan yang lama diganti dengan laporan absensi yang fungsional
      {'icon': Icons.assessment_outlined, 'label': 'Laporan Absensi', 'route': '/admin/attendance-report'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dasbor Admin'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            tooltip: 'Logout',
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Gagal memuat data: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refreshData,
                    child: const Text('Coba Lagi'),
                  )
                ],
              ),
            );
          }
          
          return RefreshIndicator(
            onRefresh: () async => _refreshData(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ringkasan', style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 16),
                  _buildStatCards(), 
                  const SizedBox(height: 24),
                  Text('Menu Manajemen', style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 16),
                  AnimationLimiter(
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16.0,
                        mainAxisSpacing: 16.0,
                        childAspectRatio: 1.2,
                      ),
                      itemCount: menuItems.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        final item = menuItems[index];
                        return AnimationConfiguration.staggeredGrid(
                          position: index,
                          columnCount: 2,
                          duration: const Duration(milliseconds: 375),
                          child: ScaleAnimation(
                            child: FadeInAnimation(
                              child: _DashboardCard(
                                icon: item['icon'],
                                label: item['label'],
                                onTap: item['route'] != null ? () => context.go(item['route']) : null,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCards() {
    // Menggunakan watch untuk memastikan widget ini rebuild saat data berubah
    final studentCount = context.watch<StudentProvider>().students.length;
    final teacherCount = context.watch<TeacherProvider>().teachers.length;
    final classCount = context.watch<ClassProvider>().classes.length;

    return StreamBuilder<int>(
      stream: context.watch<SubjectProvider>().subjectsCountStream,
      builder: (context, subjectSnapshot) {
        final subjectCount = subjectSnapshot.data ?? 0;
        return StreamBuilder<int>(
          stream: context.watch<AcademicYearProvider>().academicYearsCountStream,
          builder: (context, academicYearSnapshot) {
            final academicYearCount = academicYearSnapshot.data ?? 0;

            final List<Widget> statCards = [
              _StatCard(title: 'Total Siswa', count: studentCount.toString(), icon: Icons.people_outline, color: Colors.blue),
              _StatCard(title: 'Total Guru', count: teacherCount.toString(), icon: Icons.school_outlined, color: Colors.orange),
              _StatCard(title: 'Total Kelas', count: classCount.toString(), icon: Icons.class_outlined, color: Colors.green),
              _StatCard(title: 'Total Mapel', count: subjectCount.toString(), icon: Icons.book_outlined, color: Colors.purple),
              _StatCard(title: 'Tahun Ajaran', count: academicYearCount.toString(), icon: Icons.calendar_today_outlined, color: Colors.teal),
            ];

            return GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16.0,
                crossAxisSpacing: 16.0,
                childAspectRatio: 2.5, 
              ),
              itemCount: statCards.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) => statCards[index],
            );
          },
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String count;
  final IconData icon;
  final Color color;

  const _StatCard({required this.title, required this.count, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
        side: BorderSide(color: theme.dividerColor.withAlpha(128), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withAlpha(38),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    count,
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(title, style: theme.textTheme.bodyMedium, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _DashboardCard({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isEnabled = onTap != null;

    return Card(
      elevation: isEnabled ? 2.0 : 0.0,
      color: isEnabled ? theme.cardColor : theme.disabledColor.withAlpha(13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 40,
              color: isEnabled ? theme.colorScheme.primary : theme.colorScheme.onSurface.withAlpha(102),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isEnabled ? theme.colorScheme.onSurface : theme.colorScheme.onSurface.withAlpha(153),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
