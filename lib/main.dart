import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'presentation/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Прототип рассчитан на портретную ориентацию (см. docs/tracking-pipeline.md).
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const JoldaApp());
}

class JoldaApp extends StatelessWidget {
  const JoldaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JOLDA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
