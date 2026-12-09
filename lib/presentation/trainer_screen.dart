import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../data/pose/emulator_pose_provider.dart';
import '../data/pose/mlkit_camera_pose_provider.dart';
import '../data/pose/synthetic_arm_raise.dart';
import '../domain/analysis/reference_motion.dart';
import '../domain/analysis/session_analyzer.dart';
import '../domain/hints/hint.dart';
import '../domain/pose/pose_frame.dart';
import '../domain/pose/pose_provider.dart';
import 'avatar_view.dart';
import 'skeleton_painter.dart';
import 'strings.dart';

class TrainerScreen extends StatefulWidget {
  final bool useCamera;
  final String lang;
  const TrainerScreen({super.key, required this.useCamera, required this.lang});

  @override
  State<TrainerScreen> createState() => _TrainerScreenState();
}

class _TrainerScreenState extends State<TrainerScreen> {
  final ReferenceMotion _reference = ReferenceMotion.placeholderArmRaise;
  late final SessionAnalyzer _analyzer;

  PoseProvider? _provider;
  StreamSubscription<PoseFrame>? _sub;
  PoseFrame? _frame;
  AnalysisResult? _result;
  String? _error;
  double _amplitude = 0.5;

  @override
  void initState() {
    super.initState();
    _analyzer = SessionAnalyzer(reference: _reference);
    _start();
  }

  Future<void> _start() async {
    await _stopProvider();
    try {
      final PoseProvider p = widget.useCamera
          ? MlKitCameraPoseProvider()
          : EmulatorPoseProvider(
              SyntheticArmRaise(amplitude: _amplitude, scale: 0.9).generate(60),
            );
      _provider = p;
      _sub = p.frames.listen(_onFrame);
      await p.start(const PoseConfig());
      if (mounted) setState(() => _error = null);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  Future<void> _stopProvider() async {
    await _sub?.cancel();
    _sub = null;
    final p = _provider;
    _provider = null;
    await p?.stop();
  }

  void _onFrame(PoseFrame f) {
    final r = _analyzer.update(f);
    if (mounted) {
      setState(() {
        _frame = f;
        _result = r;
      });
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _provider?.stop();
    super.dispose();
  }

  Widget _stage() {
    final p = _provider;
    if (p is MlKitCameraPoseProvider) {
      final c = p.controller;
      if (c != null && c.value.isInitialized) {
        return Center(
          child: AspectRatio(
            aspectRatio: 1 / c.value.aspectRatio,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CameraPreview(c),
                CustomPaint(
                  painter: SkeletonPainter(
                    frame: _frame,
                    color: Colors.greenAccent,
                    mirror: p.isFrontCamera,
                  ),
                ),
              ],
            ),
          ),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }
    return Center(
      child: AspectRatio(
        aspectRatio: 3 / 4,
        child: Container(
          color: Colors.black87,
          child: CustomPaint(
            painter: SkeletonPainter(
              frame: _frame,
              color: Colors.greenAccent,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final hint = _result?.hint ?? HintKey.keepGoing;
    final score = _result?.amplitudeScore;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(ui('back', lang)),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(child: _stage()),
                Positioned(
                  top: 8,
                  right: 8,
                  child: AvatarView(
                    reference: _reference,
                    label: ui('coach', lang),
                  ),
                ),
                if (_error != null)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black87,
                      padding: const EdgeInsets.all(24),
                      alignment: Alignment.center,
                      child: Text(
                        '${ui('cameraError', lang)}\n\n$_error',
                        style: const TextStyle(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            color: const Color(0xFF111111),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    hintText(hint, lang),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${ui('score', lang)}: '
                    '${score == null ? '–' : score.toStringAsFixed(0)}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: score == null ? null : score / 100,
                    minHeight: 8,
                  ),
                  if (!widget.useCamera) ...[
                    const SizedBox(height: 8),
                    Text(ui('amplitude', lang),
                        style: const TextStyle(color: Colors.white70)),
                    Slider(
                      value: _amplitude,
                      min: 0.2,
                      max: 1.0,
                      onChanged: (v) => setState(() => _amplitude = v),
                      onChangeEnd: (_) {
                        _analyzer.reset();
                        _start();
                      },
                    ),
                    Text(ui('demoNote', lang),
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 12)),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    '${ui('notMedical', lang)}\n${ui('privacy', lang)}',
                    textAlign: TextAlign.center,
                    style:
                        const TextStyle(color: Colors.white38, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
