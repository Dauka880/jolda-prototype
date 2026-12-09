import 'package:flutter/material.dart';

import 'strings.dart';
import 'trainer_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _lang = 'ru';

  void _open(bool useCamera) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TrainerScreen(useCamera: useCamera, lang: _lang),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'JOLDA',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(ui('subtitle', _lang), textAlign: TextAlign.center),
              const SizedBox(height: 32),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'ru', label: Text('RU')),
                  ButtonSegment(value: 'kk', label: Text('KK')),
                  ButtonSegment(value: 'en', label: Text('EN')),
                ],
                selected: {_lang},
                onSelectionChanged: (s) => setState(() => _lang = s.first),
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () => _open(false),
                child: Text(ui('demo', _lang)),
              ),
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: () => _open(true),
                child: Text(ui('camera', _lang)),
              ),
              const SizedBox(height: 32),
              Text(
                '${ui('notMedical', _lang)}\n${ui('privacy', _lang)}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
