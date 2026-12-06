#!/usr/bin/env bash
# Rhythmo kurulum: android/ios klasörlerini üretir, ayarlarını yapar. lib/ ve pubspec.yaml'a dokunmaz.
set -e
cd "$(dirname "$0")"
ORG="com.grkmcomert"
BAK="$(mktemp -d)"

echo "1/6 Yedek alınıyor..."
cp -r lib "$BAK/lib"
cp pubspec.yaml "$BAK/pubspec.yaml"
cp README.md "$BAK/README.md"

echo "2/6 Platform klasörleri üretiliyor (android, ios)..."
flutter create --org "$ORG" --project-name rythmo --platforms=android,ios .

echo "3/6 Kendi dosyalar geri yükleniyor..."
rm -rf lib && cp -r "$BAK/lib" lib
cp "$BAK/pubspec.yaml" pubspec.yaml
cp "$BAK/README.md" README.md
rm -f test/widget_test.dart

echo "4/6 Paketler indiriliyor..."
flutter pub get

echo "5/6 Android ve iOS ayarları yapılıyor..."
dart tool/platform_setup.dart
dart tool/i18n_apply.dart

echo "6/6 İkon yerleştiriliyor..."
dart run flutter_launcher_icons

echo
echo "Hazır. Çalıştırmak için: flutter run"
