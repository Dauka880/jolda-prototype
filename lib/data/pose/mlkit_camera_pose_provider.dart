import 'dart:async';
import 'dart:io' show Platform;
import 'dart:ui' show Size;

import 'package:camera/camera.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../../domain/pose/pose_frame.dart';
import '../../domain/pose/pose_provider.dart';

/// Камера + Google ML Kit Pose Detection (33 точки, один человек).
/// Прототипная реализация PoseProvider (ADR-011). Кадры обрабатываются в
/// памяти и сразу отбрасываются: на диск и в сеть не уходят.
///
/// Допущение: приложение зафиксировано в портретной ориентации.
class MlKitCameraPoseProvider implements PoseProvider {
  CameraController? controller;
  bool isFrontCamera = true;

  PoseDetector? _detector;
  CameraDescription? _camera;
  bool _busy = false;
  final Stopwatch _clock = Stopwatch();
  final StreamController<PoseFrame> _out =
      StreamController<PoseFrame>.broadcast();

  @override
  PoseCapabilities get capabilities => const PoseCapabilities(maxFps: 30);

  @override
  Stream<PoseFrame> get frames => _out.stream;

  @override
  Future<void> start(PoseConfig config) async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) throw StateError('Камера не найдена');
    final cam = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );
    _camera = cam;
    isFrontCamera = cam.lensDirection == CameraLensDirection.front;

    final c = CameraController(
      cam,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: Platform.isAndroid
          ? ImageFormatGroup.nv21
          : ImageFormatGroup.bgra8888,
    );
    await c.initialize();
    controller = c;

    _detector = PoseDetector(
      options: PoseDetectorOptions(
        mode: PoseDetectionMode.stream,
        model: PoseDetectionModel.base,
      ),
    );
    _clock
      ..reset()
      ..start();
    await c.startImageStream((image) {
      _onImage(image);
    });
  }

  Future<void> _onImage(CameraImage image) async {
    if (_busy) return; // пропускаем кадры, пока идёт обработка
    _busy = true;
    try {
      final cam = _camera;
      final detector = _detector;
      if (cam == null || detector == null) return;

      final rotation = InputImageRotationValue.fromRawValue(
        cam.sensorOrientation,
      );
      final format = InputImageFormatValue.fromRawValue(image.format.raw);
      if (rotation == null || format == null || image.planes.length != 1) {
        return;
      }
      final plane = image.planes.first;
      final input = InputImage.fromBytes(
        bytes: plane.bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: rotation,
          format: format,
          bytesPerRow: plane.bytesPerRow,
        ),
      );

      // После поворота ширина и высота меняются местами при 90/270.
      final swap = rotation == InputImageRotation.rotation90deg ||
          rotation == InputImageRotation.rotation270deg;
      final w = (swap ? image.height : image.width).toDouble();
      final h = (swap ? image.width : image.height).toDouble();

      final poses = await detector.processImage(input);
      final lms = List<Landmark>.filled(
        poseLandmarkCount,
        const Landmark.hidden(),
      );
      if (poses.isNotEmpty) {
        poses.first.landmarks.forEach((type, l) {
          if (type.index < poseLandmarkCount) {
            lms[type.index] = Landmark(l.x / w, l.y / h, l.z / w, l.likelihood);
          }
        });
      }
      if (!_out.isClosed) {
        _out.add(PoseFrame(
          timestampMs: _clock.elapsedMilliseconds,
          landmarks: lms,
        ));
      }
    } catch (_) {
      // Ошибка отдельного кадра не должна ронять поток.
    } finally {
      _busy = false;
    }
  }

  @override
  Future<void> stop() async {
    final c = controller;
    controller = null;
    try {
      if (c != null && c.value.isStreamingImages) {
        await c.stopImageStream();
      }
      await c?.dispose();
    } catch (_) {}
    await _detector?.close();
    _detector = null;
    _clock.stop();
  }
}
