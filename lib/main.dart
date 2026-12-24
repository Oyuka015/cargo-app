import 'package:flutter/material.dart';

import 'core/app_config.dart';

void main() {
  runApp(const CargoApp());
}

class CargoApp extends StatelessWidget {
  const CargoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Карго',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ), 
      home: Scaffold(
        appBar: AppBar(title: const Text('Карго')),
        body: const Center(
          child: Text('1 кг-ийн тариф: ${AppConfig.tarif}₮'),
        ),
      ),
    );
  }
}
