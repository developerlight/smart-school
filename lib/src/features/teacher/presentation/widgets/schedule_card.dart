import 'package:flutter/material.dart';

import '../../../admin/domain/entities/schedule.dart';

class ScheduleCard extends StatelessWidget {
  final Schedule schedule;
  final bool isTeacherView;

  const ScheduleCard({super.key, required this.schedule, this.isTeacherView = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timeStyle = theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold);

    return Card(
      elevation: 2.0,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(schedule.subjectName, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                Text('${schedule.startTime} - ${schedule.endTime}', style: timeStyle),
              ],
            ),
            const SizedBox(height: 12.0),
            _buildInfoRow(
              context,
              icon: Icons.class_outlined,
              label: 'Kelas',
              value: schedule.className,
            ),
            if (!isTeacherView)
            Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: _buildInfoRow(
                context,
                icon: Icons.person_outline,
                label: 'Pengajar',
                value: schedule.teacherName,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, {required IconData icon, required String label, required String value}) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20.0, color: theme.colorScheme.primary),
        const SizedBox(width: 8.0),
        Text('$label:', style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(width: 6.0),
        Expanded(
          child: Text(value, style: theme.textTheme.bodyLarge, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
