import 'package:flutter/material.dart';

class AdminHomePage extends StatelessWidget {
  final Widget child;
  const AdminHomePage({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
    );
  }
}
