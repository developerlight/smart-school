import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/student_form_provider.dart';

class AddStudentPage extends StatelessWidget {
  const AddStudentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => StudentFormProvider(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tambah Siswa Baru'),
        ),
        body: Consumer<StudentFormProvider>(
          builder: (context, provider, child) {
            return Form(
              key: provider.formKey,
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  TextFormField(
                    controller: provider.nameController,
                    decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                    validator: (value) => value == null || value.isEmpty ? 'Nama tidak boleh kosong' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: provider.nisController,
                    decoration: const InputDecoration(labelText: 'Nomor Induk Siswa (NIS)'),
                    validator: (value) => value == null || value.isEmpty ? 'NIS tidak boleh kosong' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: provider.emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) => value == null || !value.contains('@') ? 'Masukkan email yang valid' : null,
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: provider.isLoading ? null : () => provider.submitForm(context),
                    child: provider.isLoading 
                        ? const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white)) 
                        : const Text('Simpan Siswa'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
