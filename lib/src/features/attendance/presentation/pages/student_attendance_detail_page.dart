import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:collection/collection.dart';

import '../../../../shared/widgets/error_data.dart';
import '../../../admin/domain/entities/student.dart';
import '../../../attendance/domain/entities/attendance.dart';
import '../../../attendance/domain/entities/attendance_status.dart';
import '../../../attendance/presentation/providers/attendance_provider.dart';
import '../../../../shared/widgets/empty_data.dart';

class StudentAttendanceDetailPage extends StatefulWidget {
  final Student student;

  const StudentAttendanceDetailPage({super.key, required this.student});

  @override
  State<StudentAttendanceDetailPage> createState() => _StudentAttendanceDetailPageState();
}

class _StudentAttendanceDetailPageState extends State<StudentAttendanceDetailPage> {
  DateTimeRange? _dateRange;
  Map<DateTime, List<Attendance>>? _groupedAttendance;

  @override
  void initState() {
    super.initState();
    // Set default date range for the current month
    final now = DateTime.now();
    _dateRange = DateTimeRange(start: DateTime(now.year, now.month, 1), end: now);
    _fetchAttendanceData();
  }

  void _fetchAttendanceData() {
    if (_dateRange == null) return;

    final provider = context.read<AttendanceProvider>();
    provider
        .getStudentAttendancesByDateRange(widget.student.id, _dateRange!)
        .then((records) {
      if (!mounted) return;
      setState(() {
        _groupedAttendance = groupBy(records, (Attendance a) => DateTime(a.date.year, a.date.month, a.date.day));
      });
    }).catchError((error) {
       if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat data absensi: $error')),
      );
    });
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2022),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
    );
    if (picked != null) {
      setState(() {
        _dateRange = picked;
        _groupedAttendance = null; // Reset data while fetching new
      });
      _fetchAttendanceData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Detail Absensi ${widget.student.name}'),
      ),
      body: Column(
        children: [
          _buildDateRangeSelector(),
          const Divider(height: 1),
          Expanded(
            child: _buildAttendanceList(),
          ),
          if (_groupedAttendance != null) _buildSummary(),
        ],
      ),
    );
  }

  Widget _buildDateRangeSelector() {
    final start = DateFormat('d MMM').format(_dateRange!.start);
    final end = DateFormat('d MMM yyyy').format(_dateRange!.end);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('$start - $end', style: Theme.of(context).textTheme.titleMedium),
          TextButton.icon(
            icon: const Icon(Icons.calendar_month_outlined),
            label: const Text('Pilih Rentang'),
            onPressed: _selectDateRange,
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceList() {
    if (_groupedAttendance == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_groupedAttendance!.isEmpty) {
      return const EmptyData(message: 'Tidak ada data absensi pada rentang tanggal ini.');
    }

    final sortedDates = _groupedAttendance!.keys.toList()..sort((a, b) => b.compareTo(a));

    return ListView.builder(
      itemCount: sortedDates.length,
      itemBuilder: (context, index) {
        final date = sortedDates[index];
        final recordsOnDate = _groupedAttendance![date]!;
        
        return ExpansionTile(
          initiallyExpanded: true,
          title: Text(
            DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          children: recordsOnDate.map((record) {
            return ListTile(
              leading: Icon(record.status.icon, color: record.status.color),
              title: Text('Pelajaran: ${record.subjectId}'), // TODO: Get Subject Name
              subtitle: Text('Guru: ${record.teacherId}'), // TODO: Get Teacher Name
              trailing: Text(
                record.status.displayName,
                style: TextStyle(color: record.status.color, fontWeight: FontWeight.w500),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildSummary() {
    final allRecords = _groupedAttendance!.values.expand((list) => list).toList();
    if (allRecords.isEmpty) return const SizedBox.shrink();

    final summary = <AttendanceStatus, int>{
      for (var status in AttendanceStatus.values) status: 0,
    };

    for (var record in allRecords) {
      summary[record.status] = (summary[record.status] ?? 0) + 1;
    }

    return Card(
      margin: EdgeInsets.zero,
      elevation: 4,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ringkasan Absensi', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: summary.entries.map((entry) {
                return _buildSummaryItem(entry.key.displayName, entry.value.toString(), entry.key.color);
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
