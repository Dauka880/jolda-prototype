import 'package:flutter/material.dart';

void main() => runApp(const JoldaApp());

class JoldaApp extends StatelessWidget {
  const JoldaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'JOLDA',
      home: Scaffold(
        body: Center(child: Text('JOLDA: прототип (шаг 1, каркас)')),
      ),
    );
  }
}
