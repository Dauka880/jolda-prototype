import 'dart:math' as math;

import '../pose/pose_frame.dart';
import 'pose_normalizer.dart';
import 'vec2.dart';

enum Joint {
  leftShoulder,
  rightShoulder,
  leftElbow,
  rightElbow,
  leftKnee,
  rightKnee,
}

/// Угол в градусах (0..180) в точке [vertex] между лучами к [a] и [c].
/// null, если какой-то точки нет или луч нулевой длины.
double? angleDeg(Vec2? a, Vec2? vertex, Vec2? c) {
  if (a == null || vertex == null || c == null) return null;
  final v1 = a - vertex;
  final v2 = c - vertex;
  final denom = v1.length * v2.length;
  if (denom < 1e-9) return null;
  final cosine = (v1.dot(v2) / denom).clamp(-1.0, 1.0).toDouble();
  return math.acos(cosine) * 180 / math.pi;
}

/// Углы суставов, которые удалось посчитать.
Map<Joint, double> computeJointAngles(NormalizedPose pose) {
  final p = pose.points;
  final result = <Joint, double>{};

  void put(Joint j, int a, int vertex, int c) {
    final v = angleDeg(p[a], p[vertex], p[c]);
    if (v != null) result[j] = v;
  }

  put(Joint.leftShoulder, Lm.leftHip, Lm.leftShoulder, Lm.leftElbow);
  put(Joint.rightShoulder, Lm.rightHip, Lm.rightShoulder, Lm.rightElbow);
  put(Joint.leftElbow, Lm.leftShoulder, Lm.leftElbow, Lm.leftWrist);
  put(Joint.rightElbow, Lm.rightShoulder, Lm.rightElbow, Lm.rightWrist);
  put(Joint.leftKnee, Lm.leftHip, Lm.leftKnee, Lm.leftAnkle);
  put(Joint.rightKnee, Lm.rightHip, Lm.rightKnee, Lm.rightAnkle);
  return result;
}
