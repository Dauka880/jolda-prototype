enum HintKey { stepBack, keepGoing, raiseArmsHigher, good }

/// Тексты подсказок. Нейтральные, без оценок человека.
/// Казахские тексты: ЧЕРНОВИК, нужна проверка носителем языка.
const Map<String, Map<HintKey, String>> hintTexts = {
  'ru': {
    HintKey.stepBack: 'Встаньте так, чтобы было видно всё тело',
    HintKey.keepGoing: 'Продолжайте, собираю данные',
    HintKey.raiseArmsHigher: 'Поднимайте руки чуть выше',
    HintKey.good: 'Хорошо, так держать',
  },
  'kk': {
    HintKey.stepBack: 'Бүкіл денеңіз көрінетіндей тұрыңыз',
    HintKey.keepGoing: 'Жалғастырыңыз, дерек жинап жатырмын',
    HintKey.raiseArmsHigher: 'Қолыңызды сәл жоғарырақ көтеріңіз',
    HintKey.good: 'Жақсы, осылай жалғастырыңыз',
  },
  'en': {
    HintKey.stepBack: 'Step back so your whole body is visible',
    HintKey.keepGoing: 'Keep going, collecting data',
    HintKey.raiseArmsHigher: 'Raise your arms a little higher',
    HintKey.good: 'Good, keep it up',
  },
};

String hintText(HintKey key, String languageCode) {
  final table = hintTexts[languageCode] ?? hintTexts['en']!;
  return table[key]!;
}
