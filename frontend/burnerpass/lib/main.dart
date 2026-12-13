
import 'package:flutter/material.dart';
import 'screens/create_secret_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BurnerPass',
      theme: ThemeData.dark(),
      home: const CreateSecretScreen(),
    );
  }
}
