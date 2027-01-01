#!/usr/bin/env bash
# Codemagic adımları (codemagic.yaml çağırır). GoLane ve Rhythmo'da aynı dosyadır; fark codemagic.yaml'daki vars'tadır.
#   ci.sh hazirla | surum | ios | android | sayfa | yama | yalniz_sayfa
# Gizli değerler Codemagic'ten gelir, günlüğe ve depoya yazılmaz.
set -euo pipefail
cd "$(dirname "$0")/.."
export LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8 FASTLANE_SKIP_UPDATE_CHECK=1 FASTLANE_OPT_OUT_USAGE=1
export PATH="$HOME/.shorebird/bin:$PATH"
# Codemagic seçeneği "True"/"False" yazar; aşağıda ve fastlane'de küçük harf beklenir.
GORSELLER=$(printf '%s' "${GORSELLER:-true}" | tr '[:upper:]' '[:lower:]')
aab=build/app/outputs/bundle/release/app-release.aab

gerekli() {
  local eksik=0
  for ad in "$@"; do
    [[ -n "${!ad:-}" ]] || { echo "EKSİK: $ad"; eksik=1; }
  done
  (( eksik == 0 )) || { echo "Codemagic'e eklenecekler: docs/CODEMAGIC.md"; exit 1; }
}

hazirla() {
  gerekli SHOREBIRD_TOKEN REVIEW_CODE CM_KEYSTORE_PATH CM_KEYSTORE_PASSWORD CM_KEY_ALIAS CM_KEY_PASSWORD
  python3 - <<'PY'
import json, os
kacis = lambda ad: os.environ[ad].replace("\\", "\\\\")
with open("android/key.properties", "w", encoding="latin-1") as f:
    for ad, v in (("storeFile", "CM_KEYSTORE_PATH"), ("storePassword", "CM_KEYSTORE_PASSWORD"),
                  ("keyAlias", "CM_KEY_ALIAS"), ("keyPassword", "CM_KEY_PASSWORD")):
        f.write(f"{ad}={kacis(v)}\n")
with open("inceleme_kodu.json", "w", encoding="utf-8") as f:
    json.dump({"REVIEW_CODE": os.environ["REVIEW_CODE"].strip()}, f)
PY
  python3 -m pip install --quiet --break-system-packages pyjwt cryptography requests \
    || python3 -m pip install --quiet pyjwt cryptography requests
  git clone --quiet --depth 1 --branch v1.6.162 https://github.com/shorebirdtech/shorebird.git "$HOME/.shorebird"
  flutter pub get
  flutter build ios --config-only --release --no-codesign
  if [ -f ios/Podfile ]; then (cd ios && pod install --repo-update); fi
  python3 tool/asc/make_profile.py
  xcode-project use-profiles
}

# Hizmet hesabının mağaza sayfasını değiştirme izni yoksa Play'in yazı ve görselleri atlanır, paket yine yüklenir.
play_sayfa() {
  if fastlane android listing dene:true images:false shots:false 2>&1 | tee /tmp/play_sayfa.log; then return; fi
  grep -q "does not have permission" /tmp/play_sayfa.log || exit 1
  echo "PLAY_SAYFA=false" >> "$CM_ENV"
  echo "UYARI: Google Play yazı ve görselleri ATLANACAK (izin yok). Bkz. docs/CODEMAGIC.md"
}

# Google Play anahtarı ve izni derlemeden önce denenir: eksikse dakikalar boşa gitmez.
surum() {
  gerekli SUPPLY_JSON_KEY_DATA
  play_sayfa
  fastlane android kod dosya:/tmp/play_kod
  local play ios pub magaza version number
  play=$(cat /tmp/play_kod)
  ios=$(app-store-connect get-latest-build-number "$APP_STORE_APP_ID" 2>/dev/null | tail -1 || true)
  [[ "$ios" =~ ^[0-9]+$ ]] || ios=$(app-store-connect get-latest-testflight-build-number "$APP_STORE_APP_ID" | tail -1)
  [[ "$play" =~ ^[0-9]+$ && "$ios" =~ ^[0-9]+$ ]] || { echo "Mağazadaki numaralar okunamadı: Play '$play', Apple '$ios'"; exit 1; }
  pub=$(awk '/^version:/ {print $2}' pubspec.yaml | tr -d '\r')
  magaza=$(python3 tool/asc/next_version.py | tail -1)   # App Store'da en son çıkan + 0.0.1
  version=$(printf '%s\n' "${pub%+*}" "$magaza" | sort -V | tail -1)
  number=$(printf '%s\n' "$play" "$ios" "$(( ${pub#*+} - 1 ))" | sort -n | tail -1)
  number=$((number + 1))
  [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Sürüm belirlenemedi: $version"; exit 1; }
  { echo "APP_VERSION=$version"; echo "BUILD_NUMBER=$number"; } >> "$CM_ENV"
  echo "İki mağaza için sürüm: $version ($number). Önceki numaralar: Play $play, Apple $ios"
}

ios() {
  shorebird release ios --build-name="$APP_VERSION" --build-number="$BUILD_NUMBER" \
    --export-options-plist="$HOME/export_options.plist"
  local ipas=(build/ios/ipa/*.ipa) dir plist o
  [[ ${#ipas[@]} == 1 && -f "${ipas[0]}" ]] || { echo "Tek bir IPA bekleniyor"; exit 1; }
  dir=$(mktemp -d)
  unzip -q "${ipas[0]}" 'Payload/*.app/Info.plist' -d "$dir"
  plist=$(ls "$dir"/Payload/*.app/Info.plist)
  oku() { /usr/libexec/PlistBuddy -c "Print :$1" "$plist"; }
  [[ "$(oku CFBundleIdentifier)" == "$BUNDLE_ID" && "$(oku CFBundleShortVersionString)" == "$APP_VERSION" \
    && "$(oku CFBundleVersion)" == "$BUILD_NUMBER" ]] || { echo "IPA kimliği ya da sürümü beklenenden farklı"; exit 1; }
  [[ "$(oku UIDeviceFamily)" == *1* && "$(oku UIDeviceFamily)" == *2* ]] || { echo "iPad desteği eksik"; exit 1; }
  for o in Portrait PortraitUpsideDown LandscapeLeft LandscapeRight; do
    oku 'UISupportedInterfaceOrientations~ipad' | grep -q "UIInterfaceOrientation$o$" || { echo "iPad yönü eksik: $o"; exit 1; }
  done
  app-store-connect publish --path "${ipas[0]}"
}

android() {
  shorebird release android --build-name="$APP_VERSION" --build-number="$BUILD_NUMBER" \
    --dart-define-from-file=inceleme_kodu.json
  local sahip
  sahip=$(keytool -printcert -jarfile "$aab")
  if [[ "$sahip" == *"Android Debug"* || "$sahip" != *SHA256* ]]; then echo "AAB yayın anahtarıyla imzalanmamış"; exit 1; fi
  fastlane android release images:"${GORSELLER:-true}" shots:"${GORSELLER:-true}" sayfa:"${PLAY_SAYFA:-true}"
}

# Önce metinler: düzenlenebilir sürümü fastlane açar. Görsellerde Apple bazen 500 verir ve fastlane 20 dk boşuna bekler:
# 1 dk beklenir, yalnız eksik kalanlar için en çok 4 kez denenir. Görseller yüklenmese de derleme sürüme bağlanır.
sayfa() {
  local eksik=0 i
  export SPACESHIP_SCREENSHOT_UPLOAD_TIMEOUT=1
  fastlane ios listing version:"$APP_VERSION" shots:false
  if [[ "${GORSELLER:-true}" == true ]]; then
    eksik=1
    for i in 1 2 3 4; do
      if fastlane ios listing version:"$APP_VERSION" meta:false; then eksik=0; break; fi
      echo "Görseller tamamlanmadı ($i. deneme)"
      sleep 20
    done
  fi
  python3 tool/asc/attach_build.py
  (( eksik == 0 )) || { echo "Derleme bağlandı ama görseller EKSİK: 'Yalnız App Store sayfası' akışını yeniden başlat."; exit 1; }
}

# Paket hazırlamadan: App Store Connect'e en son yüklenen derleme için sayfayı doldurur ve derlemeyi bağlar.
yalniz_sayfa() {
  python3 -m pip install --quiet --break-system-packages pyjwt cryptography requests \
    || python3 -m pip install --quiet pyjwt cryptography requests
  local son
  son=$(python3 tool/asc/attach_build.py son | tail -1)
  read -r APP_VERSION BUILD_NUMBER <<< "$son"
  [[ "$APP_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && "$BUILD_NUMBER" =~ ^[0-9]+$ ]] || { echo "Son derleme okunamadı: $son"; exit 1; }
  export APP_VERSION BUILD_NUMBER
  echo "Son yüklenen derleme: $APP_VERSION ($BUILD_NUMBER)"
  sayfa
}

# Mağazaya gitmeden güncelleme: iki platformda da Shorebird'deki son sürüme.
yama() {
  shorebird patch android --release-version=latest --track=stable --dart-define-from-file=inceleme_kodu.json
  shorebird patch ios --release-version=latest --track=stable --export-options-plist="$HOME/export_options.plist"
}

"$1"
