import 'package:flutter/material.dart';
import 'dart:io'; // Tambahkan ini untuk mengecek OS
import 'package:sqflite_common_ffi/sqflite_ffi.dart'; // Tambahkan library ini jika menggunakan Desktop
import 'screens/home_screen.dart';

void main() {
  // Pastikan binding Flutter sudah siap
  WidgetsFlutterBinding.ensureInitialized();

  // INI KUNCI PERBAIKANNYA: Inisialisasi database khusus untuk Windows / Linux / macOS
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(const TahuGakApp());
}

class TahuGakApp extends StatelessWidget {
  const TahuGakApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TAHU GAK?',
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}