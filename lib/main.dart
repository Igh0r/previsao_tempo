import 'package:flutter/material.dart';
import 'package:previsao_tempo/pages/splash.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Previsão do Tempo',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const Splash(),
    );
  }
}
