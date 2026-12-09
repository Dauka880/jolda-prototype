import 'package:flutter_test/flutter_test.dart';
import 'package:jolda/data/pose/synthetic_arm_raise.dart';
import 'package:jolda/domain/analysis/joint_angles.dart';
import 'package:jolda/domain/analysis/pose_normalizer.dart';
import 'package:jolda/domain/analysis/reference_motion.dart';
import 'package:jolda/domain/analysis/session_analyzer.dart';
import 'package:jolda/domain/analysis/vec2.dart';
import 'package:jolda/domain/hints/hint.dart';

AnalysisResult run(SyntheticArmRaise gen, {int frames = 120}) {
  final analyzer =
      SessionAnalyzer(reference: ReferenceMotion.placeholderArmRaise);
  late AnalysisResult last;
  for (final f in gen.generate(frames)) {
    last = analyzer.update(f);
  }
  return last;
}

void main() {
  group('angleDeg', () {
    test('прямой угол', () {
      final a = angleDeg(const Vec2(1, 0), const Vec2(0, 0), const Vec2(0, 1));
      expect(a, closeTo(90, 1e-6));
    });
    test('развёрнутый угол', () {
      final a = angleDeg(const Vec2(1, 0), const Vec2(0, 0), const Vec2(-1, 0));
      expect(a, closeTo(180, 1e-6));
    });
    test('нет точки -> null', () {
      expect(angleDeg(null, const Vec2(0, 0), const Vec2(1, 0)), isNull);
    });
  });

  group('нормализация и углы', () {
    test('угол плеча равен заданному в генераторе', () {
      const gen = SyntheticArmRaise();
      final frame = gen.frameAt(30); // t = 1000 мс -> максимум
      final pose = const PoseNormalizer().normalize(frame)!;
      final angles = computeJointAngles(pose);
      expect(angles[Joint.leftShoulder], closeTo(170, 0.01));
      expect(angles[Joint.rightShoulder], closeTo(170, 0.01));
    });

    test('сдвиг и масштаб фигуры не меняют углы', () {
      const base = SyntheticArmRaise();
      const moved = SyntheticArmRaise(offsetX: 0.1, offsetY: -0.05, scale: 0.6);
      for (final i in [0, 10, 20, 30]) {
        final a = computeJointAngles(
            const PoseNormalizer().normalize(base.frameAt(i))!);
        final b = computeJointAngles(
            const PoseNormalizer().normalize(moved.frameAt(i))!);
        expect(b[Joint.leftShoulder], closeTo(a[Joint.leftShoulder]!, 0.01));
      }
    });

    test('человек не виден -> null', () {
      const gen = SyntheticArmRaise(visible: false);
      expect(const PoseNormalizer().normalize(gen.frameAt(0)), isNull);
    });
  });

  group('SessionAnalyzer', () {
    test('пока окно не заполнено: keepGoing', () {
      final analyzer =
          SessionAnalyzer(reference: ReferenceMotion.placeholderArmRaise);
      final r = analyzer.update(const SyntheticArmRaise().frameAt(0));
      expect(r.hint, HintKey.keepGoing);
      expect(r.amplitudeScore, isNull);
    });

    test('полный размах -> высокая оценка и good', () {
      final r = run(const SyntheticArmRaise(amplitude: 1.0));
      expect(r.amplitudeScore, closeTo(100, 1));
      expect(r.hint, HintKey.good);
    });

    test('половина размаха -> около 50 и подсказка поднять выше', () {
      final r = run(const SyntheticArmRaise(amplitude: 0.5));
      expect(r.amplitudeScore, closeTo(50, 2));
      expect(r.hint, HintKey.raiseArmsHigher);
    });

    test('оценка не превышает 100 при слишком большом размахе', () {
      final r = run(const SyntheticArmRaise(minDeg: 0, maxDeg: 180));
      expect(r.amplitudeScore, lessThanOrEqualTo(100));
    });

    test('не виден человек -> stepBack', () {
      final r = run(const SyntheticArmRaise(visible: false), frames: 5);
      expect(r.hint, HintKey.stepBack);
    });

    test('оценка не зависит от положения и масштаба в кадре', () {
      final a = run(const SyntheticArmRaise(amplitude: 0.5));
      final b = run(const SyntheticArmRaise(
          amplitude: 0.5, offsetX: 0.1, offsetY: 0.05, scale: 0.7));
      expect(b.amplitudeScore, closeTo(a.amplitudeScore!, 0.5));
    });
  });

  group('тексты подсказок', () {
    test('есть текст на каждом языке для каждого ключа', () {
      for (final lang in ['ru', 'kk', 'en']) {
        for (final k in HintKey.values) {
          expect(hintText(k, lang), isNotEmpty);
        }
      }
    });
    test('неизвестный язык -> английский', () {
      expect(hintText(HintKey.good, 'xx'), hintText(HintKey.good, 'en'));
    });
  });
}
