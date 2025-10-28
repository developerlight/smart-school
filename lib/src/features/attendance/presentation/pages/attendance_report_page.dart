import 'package:flutter/material.dart';

// HALAMAN INI DIBUAT UNTUK MENGATASI ERROR PADA APP_ROUTER
// KONTENNYA MASIH PLACEHOLDER DAN PERLU DIKEMBANGKAN

class AttendanceReportPage extends StatelessWidget {
  const AttendanceReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Absensi Guru'),
      ),
      body: const Center(
        child: Text('Halaman Laporan Absensi untuk Guru - Segera Hadir!'),
      ),
    );
  }
}
