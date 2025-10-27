import 'package:flutter/material.dart';

class StudentMainPage extends StatelessWidget {
  final Widget child;
  const StudentMainPage({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
    );
  }
}
