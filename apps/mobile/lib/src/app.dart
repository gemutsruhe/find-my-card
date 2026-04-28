import 'package:flutter/material.dart';

import 'features/home/home_shell.dart';

class CardFinderApp extends StatelessWidget {
  const CardFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Card Finder',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F766E),
          secondary: const Color(0xFFF59E0B),
        ),
        useMaterial3: true,
      ),
      home: const HomeShell(),
    );
  }
}
