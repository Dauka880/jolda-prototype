import 'pose_frame.dart';

class PoseConfig {
  final int targetFps;
  final bool enable3d;
  const PoseConfig({this.targetFps = 30, this.enable3d = false});
}

class PoseCapabilities {
  final int landmarkCount;
  final bool has3d;
  final int maxFps;
  const PoseCapabilities({
    this.landmarkCount = poseLandmarkCount,
    this.has3d = false,
    this.maxFps = 30,
  });
}

/// Контракт источника поз (ADR-002). Остальное приложение знает только его.
abstract class PoseProvider {
  PoseCapabilities get capabilities;

  /// Поток результатов. Должен быть broadcast.
  Stream<PoseFrame> get frames;

  Future<void> start(PoseConfig config);
  Future<void> stop();
}
