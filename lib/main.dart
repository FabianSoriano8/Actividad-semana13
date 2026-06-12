import 'package:flutter/material.dart';
import 'screens/university_search_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Buscador de Universidades Global',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E3C72),
          brightness: Brightness.light,
          primary: const Color(0xFF1E3C72),
          secondary: const Color(0xFF2A5298),
        ),
      ),
      home: const UniversitySearchScreen(),
    );
  }
}
