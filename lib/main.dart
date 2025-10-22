// lib/main.dart

import 'package:checkmein/services/spreadsheet_service.dart';
import 'package:checkmein/views/home.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';


final getIt = GetIt.instance;

void main() {
  // Register singleton
  getIt.registerSingleton<SheetService>(SheetService());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Google Sheet Web App Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const Home(),
    );
  }
}
