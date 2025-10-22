import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import './views/home.dart'; // Your home component
import 'services/spreadsheet_service.dart'; // Your singleton or service

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  // Set up providers and routing
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<SomeService>(
          create: (_) => SomeService(), // Dependency injection
        ),
        // Add more providers as needed
      ],
      child: MaterialApp(
        title: 'My App',
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const Home(), // Home widget from separate file
          // Add more routes if needed
        },
      ),
    );
  }
}
