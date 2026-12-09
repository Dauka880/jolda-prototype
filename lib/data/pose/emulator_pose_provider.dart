import 'dart:async';

import '../../domain/pose/pose_frame.dart';
import '../../domain/pose/pose_provider.dart';

/// Источник поз без камеры: проигрывает готовые кадры (из генератора или
/// записи). Нужен для разработки и автотестов (ADR-002).
class EmulatorPoseProvider implements PoseProvider {
  final List<PoseFrame> _source;
  final bool loop;
  final int fps;

  final StreamController<PoseFrame> _controller =
      StreamController<PoseFrame>.broadcast();
  Timer? _timer;
  int _index = 0;
  int _clockMs = 0;

  EmulatorPoseProvider(this._source, {this.loop = true, this.fps = 30})
      : assert(fps > 0);

  @override
  PoseCapabilities get capabilities => PoseCapabilities(maxFps: fps);

  @override
  Stream<PoseFrame> get frames => _controller.stream;

  @override
  Future<void> start(PoseConfig config) async {
    if (_source.isEmpty || _timer != null) return;
    final period = Duration(milliseconds: (1000 / fps).round());
    _timer = Timer.periodic(period, (_) {
      if (_index >= _source.length) {
        if (!loop) {
          stop();
          return;
        }
        _index = 0;
      }
      final f = _source[_index++];
      _controller.add(PoseFrame(
        timestampMs: _clockMs,
        landmarks: f.landmarks,
        world: f.world,
        confidence: f.confidence,
      ));
      _clockMs += period.inMilliseconds;
    });
  }

  @override
  Future<void> stop() async {
    _timer?.cancel();
    _timer = null;
  }
}
