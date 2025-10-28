import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/class.dart';
import '../../domain/entities/subject.dart';
import '../../domain/entities/teacher.dart';
import '../../domain/entities/schedule.dart';
import '../providers/class_provider.dart';
import '../providers/subject_provider.dart';
import '../providers/teacher_provider.dart';
import '../providers/schedule_provider.dart';

class ScheduleFormPage extends StatefulWidget {
  final String academicYearId;
  final Schedule? schedule; // Make schedule optional for editing

  const ScheduleFormPage({super.key, required this.academicYearId, this.schedule});

  @override
  State<ScheduleFormPage> createState() => _ScheduleFormPageState();
}

class _ScheduleFormPageState extends State<ScheduleFormPage> {
  final _formKey = GlobalKey<FormState>();

  String? _selectedClassId;
  String? _selectedSubjectId;
  String? _selectedTeacherId;
  String? _selectedDay;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;

  final List<String> _days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];

  @override
  void initState() {
    super.initState();
    if (widget.schedule != null) {
      final schedule = widget.schedule!;
      _selectedClassId = schedule.classId;
      _selectedSubjectId = schedule.subjectId;
      _selectedTeacherId = schedule.teacherId;
      _selectedDay = schedule.day;
      _startTime = TimeOfDay(hour: int.parse(schedule.startTime.split(':')[0]), minute: int.parse(schedule.startTime.split(':')[1]));
      _endTime = TimeOfDay(hour: int.parse(schedule.endTime.split(':')[0]), minute: int.parse(schedule.endTime.split(':')[1]));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.schedule == null ? 'Tambah Jadwal' : 'Edit Jadwal'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildClassDropdown(),
              const SizedBox(height: 16),
              _buildSubjectDropdown(),
              const SizedBox(height: 16),
              _buildTeacherDropdown(),
              const SizedBox(height: 16),
              _buildDayDropdown(),
              const SizedBox(height: 16),
              _buildTimePickers(),
              const SizedBox(height: 32),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClassDropdown() {
    return StreamBuilder<List<Class>>(
      stream: context.read<ClassProvider>().classesStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        return DropdownButtonFormField<String>(
          initialValue: _selectedClassId,
          hint: const Text('Pilih Kelas'),
          items: snapshot.data!.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(),
          onChanged: (value) => setState(() => _selectedClassId = value),
          validator: (value) => value == null ? 'Pilih kelas' : null,
        );
      },
    );
  }

  Widget _buildSubjectDropdown() {
    return StreamBuilder<List<Subject>>(
      stream: context.read<SubjectProvider>().subjectsStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        return DropdownButtonFormField<String>(
          initialValue: _selectedSubjectId,
          hint: const Text('Pilih Mata Pelajaran'),
          items: snapshot.data!.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(),
          onChanged: (value) => setState(() => _selectedSubjectId = value),
          validator: (value) => value == null ? 'Pilih mata pelajaran' : null,
        );
      },
    );
  }

  Widget _buildTeacherDropdown() {
    return StreamBuilder<List<Teacher>>(
      stream: context.read<TeacherProvider>().teachersStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        return DropdownButtonFormField<String>(
          initialValue: _selectedTeacherId,
          hint: const Text('Pilih Guru'),
          items: snapshot.data!.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(),
          onChanged: (value) => setState(() => _selectedTeacherId = value),
          validator: (value) => value == null ? 'Pilih guru' : null,
        );
      },
    );
  }

  Widget _buildDayDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedDay,
      hint: const Text('Pilih Hari'),
      items: _days.map((day) => DropdownMenuItem(value: day, child: Text(day))).toList(),
      onChanged: (value) => setState(() => _selectedDay = value),
      validator: (value) => value == null ? 'Pilih hari' : null,
    );
  }

  Widget _buildTimePickers() {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () async {
              final time = await showTimePicker(context: context, initialTime: _startTime ?? TimeOfDay.now());
              if (time != null) setState(() => _startTime = time);
            },
            child: InputDecorator(
              decoration: const InputDecoration(labelText: 'Waktu Mulai'),
              child: Text(_startTime?.format(context) ?? 'Pilih waktu'),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: InkWell(
            onTap: () async {
              final time = await showTimePicker(context: context, initialTime: _endTime ?? TimeOfDay.now());
              if (time != null) setState(() => _endTime = time);
            },
            child: InputDecorator(
              decoration: const InputDecoration(labelText: 'Waktu Selesai'),
              child: Text(_endTime?.format(context) ?? 'Pilih waktu'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    final scheduleProvider = context.read<ScheduleProvider>();
    return ElevatedButton(
      onPressed: () async {
        if (_formKey.currentState!.validate() && _startTime != null && _endTime != null) {
          final navigator = Navigator.of(context); // Capture navigator
          final messenger = ScaffoldMessenger.of(context); // Capture scaffold messenger

          final newSchedule = Schedule(
            id: widget.schedule?.id ?? '', // Use existing id or empty for new
            academicYearId: widget.academicYearId,
            classId: _selectedClassId!,
            subjectId: _selectedSubjectId!,
            teacherId: _selectedTeacherId!,
            day: _selectedDay!,
            startTime: _startTime!.format(context),
            endTime: _endTime!.format(context),
            className: '', // Not needed for saving, but required by model
            subjectName: '', 
            teacherName: ''
          );

          bool success = false;
          if (widget.schedule == null) {
            success = await scheduleProvider.addSchedule(newSchedule);
          } else {
            success = await scheduleProvider.updateSchedule(newSchedule);
          }
          
          if (success) {
            navigator.pop();
          } else {
            messenger.showSnackBar(
              const SnackBar(content: Text('Gagal menyimpan jadwal. Silakan coba lagi.')),
            );
          }
        }
      },
      child: const Text('Simpan'),
    );
  }
}
