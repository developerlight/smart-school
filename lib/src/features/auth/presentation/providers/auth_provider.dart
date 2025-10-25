import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/user.dart';

class AuthProvider with ChangeNotifier {
  final fb_auth.FirebaseAuth _firebaseAuth = fb_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _user;
  User? get user => _user;
  bool get isLoggedIn => _user != null;

  AuthProvider() {
    // Dengar perubahan status otentikasi
    _firebaseAuth.authStateChanges().listen(_onAuthStateChanged);
  }

  // Fungsi untuk menangani perubahan status otentikasi
  Future<void> _onAuthStateChanged(fb_auth.User? firebaseUser) async {
    if (firebaseUser == null) {
      _user = null;
    } else {
      // Jika user sudah login, fetch data dari Firestore
      await _fetchUserFromFirestore(firebaseUser.uid);
    }
    notifyListeners();
  }

  Future<void> _fetchUserFromFirestore(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        _user = User.fromFirestore(doc);
      }
    } catch (e) {
      // Handle error, misalnya user auth ada tapi data di firestore tidak ada
      _user = null;
    }
  }

  Future<void> login(String email, String password) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
      // AuthStateChanges akan menangani sisanya
    } catch (e) {
      // Melempar exception agar bisa ditangkap di UI
      throw Exception('Login Gagal: Periksa kembali email dan password Anda.');
    }
  }

  Future<void> logout() async {
    await _firebaseAuth.signOut();
    _user = null;
    notifyListeners();
  }
}
