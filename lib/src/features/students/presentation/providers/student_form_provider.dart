import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StudentFormProvider with ChangeNotifier {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController nisController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> submitForm(BuildContext context) async {
    if (formKey.currentState!.validate()) {
      _setLoading(true);

      try {
        await FirebaseFirestore.instance.collection('students').add({
          'name': nameController.text,
          'nis': nisController.text,
          'email': emailController.text,
          'createdAt': FieldValue.serverTimestamp(),
        });

        // Kembali ke halaman sebelumnya setelah berhasil
        Navigator.of(context).pop();

      } catch (e) {
        // Tampilkan error jika gagal
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan data: $e')),
        );
      } finally {
        _setLoading(false);
      }
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    nameController.dispose();
    nisController.dispose();
    emailController.dispose();
    super.dispose();
  }
}
