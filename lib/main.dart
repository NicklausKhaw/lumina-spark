import 'package:flutter/material.dart';
import 'ui/game_screen.dart';
import 'theme/colors.dart';

void main() {
  runApp(const LuminaApp());
}

class LuminaApp extends StatelessWidget {
  const LuminaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lumina',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: LuminaColors.background,
        fontFamily: 'Roboto', // Default, can be changed
        useMaterial3: true,
      ),
      home: const GameScreen(),
    );
  }
}
