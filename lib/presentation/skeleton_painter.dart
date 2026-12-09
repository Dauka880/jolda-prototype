import 'package:flutter/material.dart';

import '../domain/pose/pose_frame.dart';
import '../domain/pose/skeleton.dart';

class SkeletonPainter extends CustomPainter {
  final PoseFrame? frame;
  final Color color;

  /// Зеркалить по горизонтали (фронтальная камера).
  final bool mirror;
  final double minVisibility;

  SkeletonPainter({
    required this.frame,
    required this.color,
    this.mirror = false,
    this.minVisibility = 0.5,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final f = frame;
    if (f == null || f.landmarks.length != poseLandmarkCount) return;

    Offset pos(Landmark l) => Offset(
          (mirror ? 1 - l.x : l.x) * size.width,
          l.y * size.height,
        );
    bool ok(int i) => f.landmarks[i].visibility >= minVisibility;

    final line = Paint()
      ..color = color
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final dot = Paint()..color = Colors.white;

    final used = <int>{};
    for (final c in skeletonConnections) {
      if (ok(c[0]) && ok(c[1])) {
        canvas.drawLine(pos(f.landmarks[c[0]]), pos(f.landmarks[c[1]]), line);
        used
          ..add(c[0])
          ..add(c[1]);
      }
    }
    for (final i in used) {
      canvas.drawCircle(pos(f.landmarks[i]), 5, dot);
    }
  }

  @override
  bool shouldRepaint(SkeletonPainter old) =>
      old.frame != frame || old.color != color || old.mirror != mirror;
}
