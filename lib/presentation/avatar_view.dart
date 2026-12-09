import 'package:flutter/material.dart';

import '../data/pose/synthetic_arm_raise.dart';
import '../domain/analysis/reference_motion.dart';
import 'skeleton_painter.dart';

/// Скелет-аватар: повторяет эталонное движение по кругу (ADR-005, вариант A).
class AvatarView extends StatefulWidget {
  final ReferenceMotion reference;
  final String label;
  const AvatarView({super.key, required this.reference, required this.label});

  @override
  State<AvatarView> createState() => _AvatarViewState();
}

class _AvatarViewState extends State<AvatarView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final SyntheticArmRaise _gen;

  @override
  void initState() {
    super.initState();
    final r = widget.reference;
    _gen = SyntheticArmRaise(
      minDeg: r.shoulderMinDeg,
      maxDeg: r.shoulderMaxDeg,
      periodMs: r.periodMs,
      scale: 0.8,
    );
    _anim = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: r.periodMs),
    )..repeat();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 110,
      height: 150,
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber, width: 1.5),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(widget.label,
                style: const TextStyle(color: Colors.amber, fontSize: 12)),
          ),
          Expanded(
            child: AnimatedBuilder(
              animation: _anim,
              builder: (context, _) {
                final index =
                    (_anim.value * _gen.periodMs * _gen.fps / 1000).floor();
                return CustomPaint(
                  size: Size.infinite,
                  painter: SkeletonPainter(
                    frame: _gen.frameAt(index),
                    color: Colors.amber,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
