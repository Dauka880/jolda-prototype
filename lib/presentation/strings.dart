/// Тексты интерфейса. Казахские: ЧЕРНОВИК, нужна проверка носителем языка.
const Map<String, Map<String, String>> uiStrings = {
  'ru': {
    'subtitle': 'Прототип: поза, метрика, подсказка',
    'demo': 'Демо без камеры',
    'camera': 'Запустить с камерой',
    'notMedical': 'Не медицинское приложение. Контент демонстрационный.',
    'privacy': 'Видео не сохраняется и не отправляется.',
    'coach': 'Тренер',
    'score': 'Оценка амплитуды',
    'amplitude': 'Размах движения (демо)',
    'demoNote': 'Демо: синтетическое движение, камера не используется',
    'cameraError': 'Не удалось запустить камеру',
    'back': 'Назад',
  },
  'kk': {
    'subtitle': 'Прототип: поза, метрика, кеңес',
    'demo': 'Камерасыз демо',
    'camera': 'Камерамен іске қосу',
    'notMedical': 'Медициналық қосымша емес. Мазмұн демонстрациялық.',
    'privacy': 'Бейне сақталмайды және жіберілмейді.',
    'coach': 'Жаттықтырушы',
    'score': 'Амплитуда бағасы',
    'amplitude': 'Қозғалыс амплитудасы (демо)',
    'demoNote': 'Демо: жасанды қозғалыс, камера қолданылмайды',
    'cameraError': 'Камераны іске қосу мүмкін болмады',
    'back': 'Артқа',
  },
  'en': {
    'subtitle': 'Prototype: pose, metric, hint',
    'demo': 'Demo without camera',
    'camera': 'Start with camera',
    'notMedical': 'Not a medical app. Content is for demonstration only.',
    'privacy': 'Video is never saved or sent anywhere.',
    'coach': 'Coach',
    'score': 'Amplitude score',
    'amplitude': 'Movement amplitude (demo)',
    'demoNote': 'Demo: synthetic motion, camera is not used',
    'cameraError': 'Could not start the camera',
    'back': 'Back',
  },
};

String ui(String key, String lang) =>
    (uiStrings[lang] ?? uiStrings['en']!)[key] ?? key;
