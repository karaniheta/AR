import 'package:flutter/material.dart';
import 'package:vasu/ARScreen.dart';
import 'package:vasu/abc.dart' hide ARScreen;


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
         colorScheme: ColorScheme.fromSeed(seedColor: Color.fromARGB(146, 255, 86, 249)),
      ),
      home: const ARScreen(),
    );
  }
}

