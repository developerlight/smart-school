import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../admin/presentation/providers/student_provider.dart';
import '../../../admin/presentation/providers/class_provider.dart';
import '../../../admin/domain/entities/student.dart';
import '../../../admin/domain/entities/class.dart';
import '../../../../shared/widgets/empty_state_widget.dart';

class StudentHomePage extends StatefulWidget {
  const StudentHomePage({super.key});

  @override
  State<StudentHomePage> createState() => _StudentHomePageState();
}

class _StudentHomePageState extends State<StudentHomePage> {

  @override
  void initState() {
    super.initState();
    // Ambil data siswa jika belum ada saat halaman dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentProvider>().fetchStudents();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final studentProvider = context.watch<StudentProvider>();
    final theme = Theme.of(context);
    
    // -- PERBAIKAN LOGIKA: Mencari siswa berdasarkan email, bukan nama --
    final Student? currentStudent = studentProvider.findStudentByEmail(authProvider.user?.email);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dasbor Siswa'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            tooltip: 'Logout',
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => studentProvider.fetchStudents(),
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildWelcomeCard(currentStudent, studentProvider.isLoading, theme),
            const SizedBox(height: 24),
            if (studentProvider.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (currentStudent?.classId != null)
              _buildClassInfoSection(currentStudent!.classId!, theme)
            else
              const EmptyStateWidget(
                icon: Icons.class_outlined,
                message: 'Anda Belum Terdaftar di Kelas',
                details: 'Hubungi admin sekolah untuk memasukkan Anda ke kelas yang sesuai.',
              ),
            const SizedBox(height: 24),
            _buildAcademicMenu(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(Student? student, bool isLoading, ThemeData theme) {
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Selamat Datang, ${student?.name ?? 'Siswa'}',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (isLoading && student == null)
              const LinearProgressIndicator()
            else if (student != null)
               Chip(
                  label: Text('NIS: ${student.nis}'),
                  backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                  labelStyle: TextStyle(color: theme.colorScheme.onSurface, fontWeight: FontWeight.w600),
                  side: BorderSide(color: theme.colorScheme.primary.withOpacity(0.3)),
                )
            else
              const Text('Gagal memuat detail siswa. Coba refresh halaman.'),
          ],
        ),
      ),
    );
  }

  Widget _buildClassInfoSection(String classId, ThemeData theme) {
    final classProvider = context.read<ClassProvider>();
    return StreamBuilder<Class?>(
      stream: classProvider.getStreamedClassById(classId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(child: Padding(padding: EdgeInsets.all(32.0), child: Center(child: CircularProgressIndicator())));
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return const Card(child: ListTile(title: Text('Gagal memuat data kelas.'), subtitle: Text('Kelas mungkin telah dihapus.')));
        }
        final studentClass = snapshot.data!;
        return Card(
          elevation: 4.0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(studentClass.name, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                Text('Wali Kelas', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.person_pin_circle_outlined, color: theme.colorScheme.secondary, size: 28),
                    const SizedBox(width: 12),
                    Text(studentClass.homeroomTeacherName, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAcademicMenu(ThemeData theme) {
    final List<Map<String, dynamic>> menuItems = [
      {'icon': Icons.calendar_today_outlined, 'label': 'Jadwal Pelajaran', 'route': null},
      {'icon': Icons.grading_outlined, 'label': 'Lihat Nilai', 'route': null},
      {'icon': Icons.check_circle_outline, 'label': 'Absensi', 'route': null},
      {'icon': Icons.payment_outlined, 'label': 'Info Pembayaran', 'route': null},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Menu Akademik', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 16),
        GridView.builder(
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
            return _DashboardCard(
              icon: item['icon'],
              label: item['label'],
              onTap: item['route'] != null ? () {} : null,
            );
          },
        ),
      ],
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
      elevation: isEnabled ? 2 : 0,
      color: isEnabled ? theme.cardColor : theme.disabledColor.withOpacity(0.05),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 40,
              color: isEnabled ? theme.colorScheme.primary : theme.colorScheme.onSurface.withOpacity(0.4),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(label, textAlign: TextAlign.center, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: isEnabled ? theme.colorScheme.onSurface : theme.colorScheme.onSurface.withOpacity(0.6))),
            ),
          ],
        ),
      ),
    );
  }
}
