import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/schedule.dart';
import '../../domain/entities/subject.dart';
import '../../domain/entities/teacher.dart';

class ScheduleDetailTile extends StatefulWidget {
  final ClassSchedule schedule;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const ScheduleDetailTile({
    super.key,
    required this.schedule,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  State<ScheduleDetailTile> createState() => _ScheduleDetailTileState();
}

class _ScheduleDetailTileState extends State<ScheduleDetailTile> {
  Future<Map<String, String>>? _detailsFuture;

  @override
  void initState() {
    super.initState();
    _detailsFuture = _fetchDetails();
  }

  Future<Map<String, String>> _fetchDetails() async {
    final subjectDoc = await FirebaseFirestore.instance.collection('subjects').doc(widget.schedule.subjectId).get();
    final teacherDoc = await FirebaseFirestore.instance.collection('teachers').doc(widget.schedule.teacherId).get();
    
    final subject = Subject.fromFirestore(subjectDoc);
    final teacher = Teacher.fromFirestore(teacherDoc);

    return {
      'subjectName': subject.name,
      'teacherName': teacher.name,
    };
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, String>>(
      future: _detailsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const ListTile(title: Text('Memuat...'), subtitle: Text('...'));
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return ListTile(
            title: const Text('Error', style: TextStyle(color: Colors.red)),
            subtitle: Text('Gagal memuat detail jadwal'),
            leading: Text('${widget.schedule.startTime} - ${widget.schedule.endTime}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
          );
        }

        final details = snapshot.data!;
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
          leading: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
               Text(widget.schedule.startTime, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
               Text(widget.schedule.endTime, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          title: Text(details['subjectName']!),
          subtitle: Text('oleh ${details['teacherName']!}'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(icon: const Icon(Icons.edit_outlined, color: Colors.blue), onPressed: widget.onEdit, tooltip: 'Edit'),
              IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: widget.onDelete, tooltip: 'Hapus'),
            ],
          ),
        );
      },
    );
  }
}
