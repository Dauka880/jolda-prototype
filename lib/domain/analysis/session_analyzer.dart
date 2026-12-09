import '../hints/hint.dart';
import '../pose/pose_frame.dart';
import 'joint_angles.dart';
import 'pose_normalizer.dart';
import 'reference_motion.dart';

class AnalysisResult {
  /// 0..100 или null, пока недостаточно данных.
  final double? amplitudeScore;
  final HintKey hint;
  const AnalysisResult(this.amplitudeScore, this.hint);
}

/// Одна метрика прототипа: амплитуда подъёма рук относительно эталона.
/// Больше эталона не поощряется (оценка ограничена 100).
class SessionAnalyzer {
  final ReferenceMotion reference;
  final int windowFrames;
  final double goodThreshold;
  final PoseNormalizer normalizer;

  final List<double> _window = [];

  SessionAnalyzer({
    required this.reference,
    this.windowFrames = 90,
    this.goodThreshold = 70,
    this.normalizer = const PoseNormalizer(),
  });

  AnalysisResult update(PoseFrame frame) {
    final pose = normalizer.normalize(frame);
    if (pose == null) return const AnalysisResult(null, HintKey.stepBack);

    final angles = computeJointAngles(pose);
    final values = <double>[
      if (angles[Joint.leftShoulder] != null) angles[Joint.leftShoulder]!,
      if (angles[Joint.rightShoulder] != null) angles[Joint.rightShoulder]!,
    ];
    if (values.isEmpty) return const AnalysisResult(null, HintKey.stepBack);

    _window.add(values.reduce((a, b) => a + b) / values.length);
    if (_window.length > windowFrames) _window.removeAt(0);
    if (_window.length < windowFrames) {
      return const AnalysisResult(null, HintKey.keepGoing);
    }

    var lo = _window.first;
    var hi = _window.first;
    for (final v in _window) {
      if (v < lo) lo = v;
      if (v > hi) hi = v;
    }
    final ratio = (hi - lo) / reference.shoulderRangeDeg;
    final score = (ratio.clamp(0.0, 1.0).toDouble()) * 100;
    final hint = score < goodThreshold ? HintKey.raiseArmsHigher : HintKey.good;
    return AnalysisResult(score, hint);
  }

  void reset() => _window.clear();
}
