import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/schedule.dart';
import '../../domain/entities/class.dart';
import '../../domain/entities/subject.dart';
import '../../domain/entities/teacher.dart';
import '../providers/schedule_provider.dart';

class ScheduleFormPage extends StatefulWidget {
  final Class selectedClass;
  final ClassSchedule? schedule; // Null for Add, non-null for Edit

  const ScheduleFormPage({super.key, required this.selectedClass, this.schedule});

  @override
  State<ScheduleFormPage> createState() => _ScheduleFormPageState();
}

class _ScheduleFormPageState extends State<ScheduleFormPage> {
  final _formKey = GlobalKey<FormState>();
  
  // Form state
  String? _selectedDay;
  String? _selectedSubjectId;
  String? _selectedTeacherId;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  
  bool get isEditMode => widget.schedule != null;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      final s = widget.schedule!;
      _selectedDay = s.day;
      _selectedSubjectId = s.subjectId;
      _selectedTeacherId = s.teacherId;
      _startTime = TimeOfDay(hour: int.parse(s.startTime.split(':')[0]), minute: int.parse(s.startTime.split(':')[1]));
      _endTime = TimeOfDay(hour: int.parse(s.endTime.split(':')[0]), minute: int.parse(s.endTime.split(':')[1]));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Jadwal' : 'Tambah Jadwal'),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _getDropdownData(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final subjects = snapshot.data!['subjects'] as List<Subject>;
          final teachers = snapshot.data!['teachers'] as List<Teacher>;

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                _buildDayDropdown(),
                const SizedBox(height: 16),
                _buildSubjectDropdown(subjects),
                const SizedBox(height: 16),
                _buildTeacherDropdown(teachers),
                const SizedBox(height: 24),
                _buildTimePickers(),
                const SizedBox(height: 32),
                _buildSubmitButton(),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<Map<String, dynamic>> _getDropdownData() async {
    final scheduleProvider = context.read<ScheduleProvider>();
    final subjects = await scheduleProvider.getSubjects();
    final teachers = await scheduleProvider.getTeachers();
    return {'subjects': subjects, 'teachers': teachers};
  }

  Widget _buildDayDropdown() {
    final days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];
    return DropdownButtonFormField<String>(
      value: _selectedDay,
      hint: const Text('Pilih Hari'),
      decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Hari'),
      items: days.map((day) => DropdownMenuItem(value: day, child: Text(day))).toList(),
      onChanged: (value) => setState(() => _selectedDay = value),
      validator: (value) => value == null ? 'Hari tidak boleh kosong' : null,
    );
  }
  
  Widget _buildSubjectDropdown(List<Subject> subjects) {
     return DropdownButtonFormField<String>(
      value: _selectedSubjectId,
      hint: const Text('Pilih Mata Pelajaran'),
      decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Mata Pelajaran'),
      items: subjects.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))).toList(),
      onChanged: (value) => setState(() => _selectedSubjectId = value),
       validator: (value) => value == null ? 'Mata Pelajaran tidak boleh kosong' : null,
    );
  }
  
  Widget _buildTeacherDropdown(List<Teacher> teachers) {
      return DropdownButtonFormField<String>(
      value: _selectedTeacherId,
      hint: const Text('Pilih Guru'),
      decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Guru Pengajar'),
      items: teachers.map((t) => DropdownMenuItem(value: t.id, child: Text(t.name))).toList(),
      onChanged: (value) => setState(() => _selectedTeacherId = value),
       validator: (value) => value == null ? 'Guru tidak boleh kosong' : null,
    );
  }

  Widget _buildTimePickers() {
    return Row(
      children: [
        Expanded(child: _timePickerInput('Jam Mulai', _startTime, (time) => setState(() => _startTime = time))),
        const SizedBox(width: 16),
        Expanded(child: _timePickerInput('Jam Selesai', _endTime, (time) => setState(() => _endTime = time))),
      ],
    );
  }
  
  Widget _timePickerInput(String label, TimeOfDay? time, Function(TimeOfDay) onSelect) {
    final controller = TextEditingController(text: time?.format(context) ?? '');
    return TextFormField(
      controller: controller,
      readOnly: true,
      decoration: InputDecoration(border: const OutlineInputBorder(), labelText: label),
      onTap: () async {
        final selectedTime = await showTimePicker(context: context, initialTime: time ?? TimeOfDay.now());
        if (selectedTime != null) {
          onSelect(selectedTime);
        }
      },
      validator: (value) => (value == null || value.isEmpty) ? 'Jam tidak boleh kosong' : null,
    );
  }

  Widget _buildSubmitButton() {
    final provider = context.read<ScheduleProvider>();
    return ElevatedButton(
      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
      child: provider.isLoading ? const CircularProgressIndicator() : const Text('Simpan Jadwal'),
      onPressed: provider.isLoading ? null : () async {
        if (_formKey.currentState!.validate()) {
          final newSchedule = ClassSchedule(
            id: isEditMode ? widget.schedule!.id : '', // ID is handled by Firestore for adds
            classId: widget.selectedClass.id,
            day: _selectedDay!,
            subjectId: _selectedSubjectId!,
            teacherId: _selectedTeacherId!,
            startTime: '${_startTime!.hour.toString().padLeft(2, '0')}:${_startTime!.minute.toString().padLeft(2, '0')}',
            endTime: '${_endTime!.hour.toString().padLeft(2, '0')}:${_endTime!.minute.toString().padLeft(2, '0')}',
          );

          bool success = isEditMode 
              ? await provider.updateSchedule(newSchedule)
              : await provider.addSchedule(newSchedule);

          if (success && mounted) {
            Navigator.of(context).pop();
          } else if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.error ?? 'Gagal menyimpan')));
          }
        }
      },
    );
  }
}
