import 'package:flutter/material.dart';
import 'screens/waiter_screen.dart';

void main() {
  runApp(const LaSantaClubApp());
}

class LaSantaClubApp extends StatelessWidget {
  const LaSantaClubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'La Santa Club',
      theme: ThemeData(useMaterial3: true),
      home: const WaiterScreen(),
    );
  }
}