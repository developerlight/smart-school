import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../../../shared/widgets/empty_data.dart';
import '../../../../shared/widgets/error_data.dart';
import '../../domain/entities/academic_year.dart';
import '../providers/academic_year_provider.dart';

class AcademicYearListPage extends StatelessWidget {
  const AcademicYearListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Tahun Ajaran'),
      ),
      body: StreamBuilder<List<AcademicYear>>(
        stream: context.watch<AcademicYearProvider>().academicYearsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorData(message: snapshot.error.toString());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const EmptyData(message: 'Belum ada data tahun ajaran. Silakan tambahkan satu.');
          }

          final years = snapshot.data!;
          return AnimationLimiter(
            child: ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: years.length,
              itemBuilder: (context, index) {
                final year = years[index];
                return AnimationConfiguration.staggeredList(
                  position: index,
                  duration: const Duration(milliseconds: 375),
                  child: SlideAnimation(
                    verticalOffset: 50.0,
                    child: FadeInAnimation(
                      child: _buildYearCard(context, year),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddYearDialog(context),
        tooltip: 'Tambah Tahun Ajaran',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildYearCard(BuildContext context, AcademicYear year) {
    final theme = Theme.of(context);
    final provider = context.read<AcademicYearProvider>();

    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
        side: BorderSide(color: year.isActive ? theme.colorScheme.primary : Colors.transparent, width: 1.5),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(year.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: year.isActive ? FontWeight.bold : FontWeight.normal)),
        leading: Icon(Icons.calendar_today_outlined, color: year.isActive ? theme.colorScheme.primary : Colors.grey),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (year.isActive)
              const Chip(label: Text('Aktif'), backgroundColor: Colors.green, labelStyle: TextStyle(color: Colors.white)),
            if (!year.isActive)
              ElevatedButton(
                onPressed: () => provider.setActiveYear(year.id),
                child: const Text('Aktifkan'),
              ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _confirmDelete(context, year),
              tooltip: 'Hapus',
            ),
          ],
        ),
      ),
    );
  }

  void _showAddYearDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final provider = context.read<AcademicYearProvider>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Tahun Ajaran Baru'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Tahun Ajaran (e.g., 2024/2025)',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || !RegExp(r'^\d{4}/\d{4}$').hasMatch(value)) {
                return 'Format harus YYYY/YYYY (contoh: 2024/2025)';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Batal'),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          FilledButton(
            child: const Text('Simpan'),
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final success = await provider.addAcademicYear(name: nameController.text);
                if (success && context.mounted) {
                  Navigator.of(ctx).pop();
                } else {
                  // Bisa tambahkan notifikasi error jika perlu
                }
              }
            },
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, AcademicYear year) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text(
            'Anda yakin ingin menghapus tahun ajaran "${year.name}"?\n\nPerhatian: Jika tahun ajaran ini sudah digunakan pada data lain (jadwal, dll), menghapusnya dapat menyebabkan masalah referensi.'),
        actions: [
          TextButton(
            child: const Text('Batal'),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          FilledButton(
            child: const Text('Hapus'),
            onPressed: () {
              context.read<AcademicYearProvider>().deleteAcademicYear(year.id);
              Navigator.of(ctx).pop();
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
          ),
        ],
      ),
    );
  }
}
