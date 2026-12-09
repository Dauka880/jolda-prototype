import '../pose/pose_frame.dart';
import 'vec2.dart';

/// Точки в системе тела: центр = середина таза, единица = длина торса.
/// Точки с низкой visibility = null.
class NormalizedPose {
  final List<Vec2?> points;
  const NormalizedPose(this.points);
}

/// Нормализация: убирает зависимость от положения в кадре и роста/расстояния.
/// Поворот корпуса пока не компенсируется (см. docs/tracking-pipeline.md).
class PoseNormalizer {
  final double minVisibility;
  const PoseNormalizer({this.minVisibility = 0.5});

  /// null, если не видны плечи и бёдра (нет опоры для масштаба).
  NormalizedPose? normalize(PoseFrame frame) {
    final l = frame.landmarks;
    if (l.length != poseLandmarkCount) return null;

    final anchors = [
      l[Lm.leftShoulder],
      l[Lm.rightShoulder],
      l[Lm.leftHip],
      l[Lm.rightHip],
    ];
    if (anchors.any((a) => a.visibility < minVisibility)) return null;

    final midShoulder = Vec2(
      (l[Lm.leftShoulder].x + l[Lm.rightShoulder].x) / 2,
      (l[Lm.leftShoulder].y + l[Lm.rightShoulder].y) / 2,
    );
    final midHip = Vec2(
      (l[Lm.leftHip].x + l[Lm.rightHip].x) / 2,
      (l[Lm.leftHip].y + l[Lm.rightHip].y) / 2,
    );
    final torso = (midShoulder - midHip).length;
    if (torso < 1e-6) return null;

    final pts = l
        .map<Vec2?>((p) => p.visibility >= minVisibility
            ? Vec2((p.x - midHip.x) / torso, (p.y - midHip.y) / torso)
            : null)
        .toList();
    return NormalizedPose(pts);
  }
}
