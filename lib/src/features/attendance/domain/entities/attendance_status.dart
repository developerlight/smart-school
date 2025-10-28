import 'package:flutter/material.dart';

enum AttendanceStatus {
  hadir,
  sakit,
  izin,
  alpa;

  String get displayName {
    switch (this) {
      case AttendanceStatus.hadir:
        return 'Hadir';
      case AttendanceStatus.sakit:
        return 'Sakit';
      case AttendanceStatus.izin:
        return 'Izin';
      case AttendanceStatus.alpa:
        return 'Alpa';
    }
  }

  Color get color {
    switch (this) {
      case AttendanceStatus.hadir:
        return Colors.green;
      case AttendanceStatus.sakit:
        return Colors.orange;
      case AttendanceStatus.izin:
        return Colors.blue;
      case AttendanceStatus.alpa:
        return Colors.red;
    }
  }
}
