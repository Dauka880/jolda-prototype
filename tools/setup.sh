#!/usr/bin/env bash
# Одноразовая подготовка: создаёт android/ и ios/, добавляет разрешения камеры.
# Запускать из корня проекта: bash tools/setup.sh
set -euo pipefail

if ! command -v flutter >/dev/null; then
  echo "Flutter не найден. См. docs/run-guide.md, раздел 1." >&2
  exit 1
fi

flutter create --project-name jolda --org kz.jolda --platforms=android,ios .
# flutter create добавляет тест, который ссылается на несуществующий MyApp.
rm -f test/widget_test.dart

# Android: разрешение на камеру
MANIFEST=android/app/src/main/AndroidManifest.xml
if ! grep -q "android.permission.CAMERA" "$MANIFEST"; then
  # perl есть и на macOS, и на Linux (BSD sed не поддерживает адрес 0,/re/)
  perl -0pi -e 's/(<manifest[^>]*>)/$1\n    <uses-permission android:name="android.permission.CAMERA"\/>/' "$MANIFEST"
  echo "Добавлено разрешение CAMERA в AndroidManifest.xml"
fi

# iOS: описание использования камеры (только macOS)
PLIST=ios/Runner/Info.plist
if [ -x /usr/libexec/PlistBuddy ]; then
  /usr/libexec/PlistBuddy -c "Add :NSCameraUsageDescription string JOLDA использует камеру для определения позы. Видео не сохраняется и не отправляется." "$PLIST" 2>/dev/null \
    && echo "Добавлено NSCameraUsageDescription" \
    || echo "NSCameraUsageDescription уже есть"
else
  echo "Не macOS: добавьте NSCameraUsageDescription в $PLIST вручную."
fi

flutter pub get
echo
echo "Готово. Дальше: flutter test, затем flutter run (см. docs/run-guide.md)."
