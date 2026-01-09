import 'package:checkmein/utils/theme_data.dart';
import 'package:flutter/material.dart';
import 'utils/locator.dart';
import 'views/home.dart';

void main() {
  // Ensure widgets are bound before async calls
  WidgetsFlutterBinding.ensureInitialized();

  setupLocator(); // Initialisation du Singleton
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Theme Demo',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      home: HomePage(),
    );
  }
}
