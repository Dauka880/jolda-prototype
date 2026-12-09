/// Статус контента (docs/heritage-pipeline.md). Пользователю показывается
/// только approved; в прототипе всё placeholder.
enum ReferenceStatus { placeholder, inReview, approved }

/// Минимальный эталон прототипа: диапазон угла плеча за цикл.
/// Полный формат (кадры, фазы, источник) описан в ADR-007 и будет позже.
class ReferenceMotion {
  final String id;
  final ReferenceStatus status;
  final double shoulderMinDeg;
  final double shoulderMaxDeg;
  final int periodMs;

  const ReferenceMotion({
    required this.id,
    required this.status,
    required this.shoulderMinDeg,
    required this.shoulderMaxDeg,
    required this.periodMs,
  });

  double get shoulderRangeDeg => shoulderMaxDeg - shoulderMinDeg;

  /// Технический пример «подъём рук». Не танец, не Heritage.
  static const ReferenceMotion placeholderArmRaise = ReferenceMotion(
    id: 'placeholder-arm-raise',
    status: ReferenceStatus.placeholder,
    shoulderMinDeg: 10,
    shoulderMaxDeg: 170,
    periodMs: 2000,
  );
}
