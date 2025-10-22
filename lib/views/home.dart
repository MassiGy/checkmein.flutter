import 'package:flutter/material.dart';
import '../services/spreadsheet_service.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    final someService = getIt<SomeService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Page'),
      ),
      body: Center(
        child: Text(someService.fetchData()),
      ),
    );
  }
}
