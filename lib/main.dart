import 'package:flutter/material.dart';
import './views/home.dart';
import 'services/spreadsheet_service.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

void main() {
  // Register your services here
  getIt.registerSingleton<SomeService>(SomeService());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Check me in',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const Home(),
        // Other routes here
      },
    );
  }
}
