import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/academic_year.dart';
import '../providers/academic_year_provider.dart';

class AcademicYearListPage extends StatelessWidget {
  const AcademicYearListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AcademicYearProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Tahun Ajaran'),
      ),
      body: StreamBuilder<List<AcademicYear>>(
        stream: provider.academicYearsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Belum ada tahun ajaran.'));
          }
          final academicYears = snapshot.data!;

          return ListView.builder(
            itemCount: academicYears.length,
            itemBuilder: (context, index) {
              final year = academicYears[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  title: Text(year.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(year.semester, style: const TextStyle(color: Colors.grey)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (year.isActive)
                        const Chip(label: Text('Aktif'), backgroundColor: Colors.green, padding: EdgeInsets.zero),
                      Switch(
                        value: year.isActive,
                        onChanged: (value) {
                          if (value) { // Hanya proses jika diaktifkan
                            provider.setActiveAcademicYear(year.id);
                          }
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.delete_outline, color: Colors.red.withAlpha(200)),
                        onPressed: () => _confirmDelete(context, provider, year.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/admin/academic-years/add'),
        tooltip: 'Tambah Tahun Ajaran',
        child: const Icon(Icons.add),
      ),
    );
  }

  void _confirmDelete(BuildContext context, AcademicYearProvider provider, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: const Text('Anda yakin ingin menghapus tahun ajaran ini? Tindakan ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(child: const Text('Batal'), onPressed: () => Navigator.of(ctx).pop()),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
            onPressed: () {
              provider.deleteAcademicYear(id);
              Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    );
  }
}
