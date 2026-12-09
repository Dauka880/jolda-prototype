import 'dart:math' as math;

import '../../domain/pose/pose_frame.dart';

/// Синтетическое движение «подъём рук» для эмулятора и тестов.
/// Угол руки от положения «вниз» (0) до «вверх» (180), плавно туда-обратно.
/// Это не танец и не Heritage-контент, а технический генератор.
class SyntheticArmRaise {
  final double minDeg;
  final double maxDeg;

  /// 1.0 = полный размах, 0.5 = половина.
  final double amplitude;
  final int periodMs;
  final int fps;

  /// false = человек не виден (все точки скрыты).
  final bool visible;

  /// Сдвиг и масштаб фигуры в кадре (для проверки нормализации).
  final double offsetX;
  final double offsetY;
  final double scale;

  const SyntheticArmRaise({
    this.minDeg = 10,
    this.maxDeg = 170,
    this.amplitude = 1.0,
    this.periodMs = 2000,
    this.fps = 30,
    this.visible = true,
    this.offsetX = 0,
    this.offsetY = 0,
    this.scale = 1,
  });

  double angleAt(double tMs) {
    final phase = 0.5 - 0.5 * math.cos(2 * math.pi * tMs / periodMs);
    return minDeg + (maxDeg - minDeg) * amplitude * phase;
  }

  PoseFrame frameAt(int index) {
    final tMs = index * 1000 / fps;
    final landmarks = List<Landmark>.filled(
      poseLandmarkCount,
      const Landmark.hidden(),
    );
    if (visible) {
      const torso = 0.2;
      const arm = 0.18;
      const halfWidth = 0.1;
      const shoulderY = 0.4;
      const hipY = shoulderY + torso;
      final theta = angleAt(tMs) * math.pi / 180;

      Landmark pt(double x, double y) => Landmark(
            0.5 + offsetX + (x - 0.5) * scale,
            0.5 + offsetY + (y - 0.5) * scale,
            0,
            1,
          );

      void side(int shoulder, int elbow, int wrist, int hip, int knee,
          int ankle, double sign) {
        final sx = 0.5 + sign * halfWidth;
        final dx = sign * math.sin(theta);
        final dy = math.cos(theta);
        landmarks[shoulder] = pt(sx, shoulderY);
        landmarks[elbow] = pt(sx + arm * dx, shoulderY + arm * dy);
        landmarks[wrist] = pt(sx + 2 * arm * dx, shoulderY + 2 * arm * dy);
        landmarks[hip] = pt(sx, hipY);
        landmarks[knee] = pt(sx, hipY + 0.2);
        landmarks[ankle] = pt(sx, hipY + 0.4);
      }

      side(Lm.leftShoulder, Lm.leftElbow, Lm.leftWrist, Lm.leftHip,
          Lm.leftKnee, Lm.leftAnkle, 1);
      side(Lm.rightShoulder, Lm.rightElbow, Lm.rightWrist, Lm.rightHip,
          Lm.rightKnee, Lm.rightAnkle, -1);
    }
    return PoseFrame(timestampMs: tMs.round(), landmarks: landmarks);
  }

  List<PoseFrame> generate(int count) =>
      List<PoseFrame>.generate(count, frameAt);
}
