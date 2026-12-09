/// Число точек в единой схеме (MediaPipe Pose, см. docs/tracking-pipeline.md).
const int poseLandmarkCount = 33;

/// Индексы нужных точек единой схемы.
class Lm {
  Lm._();
  static const int leftShoulder = 11;
  static const int rightShoulder = 12;
  static const int leftElbow = 13;
  static const int rightElbow = 14;
  static const int leftWrist = 15;
  static const int rightWrist = 16;
  static const int leftHip = 23;
  static const int rightHip = 24;
  static const int leftKnee = 25;
  static const int rightKnee = 26;
  static const int leftAnkle = 27;
  static const int rightAnkle = 28;
}

/// Одна точка тела. x, y в долях кадра (0..1), z относительная глубина.
class Landmark {
  final double x;
  final double y;
  final double z;

  /// 0..1: насколько точка видна. 0 = нет данных.
  final double visibility;

  const Landmark(this.x, this.y, this.z, this.visibility);

  const Landmark.hidden()
      : x = 0,
        y = 0,
        z = 0,
        visibility = 0;
}

/// Результат определения позы на одном кадре. Видео сюда не попадает.
class PoseFrame {
  final int timestampMs;
  final List<Landmark> landmarks;

  /// Метры, если движок отдаёт 3D. В прототипе не используется (ADR-003).
  final List<Landmark>? world;
  final double? confidence;

  const PoseFrame({
    required this.timestampMs,
    required this.landmarks,
    this.world,
    this.confidence,
  });
}
