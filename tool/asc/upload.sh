#!/usr/bin/env bash
set -euo pipefail

release=$(awk '/^version:/ {print $2}' pubspec.yaml)
[[ "$release" =~ ^([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)$ ]] || { echo "Geçersiz sürüm: $release"; exit 1; }
version=${BASH_REMATCH[1]}
number=${BASH_REMATCH[2]}

latest=$(app-store-connect get-latest-testflight-build-number 6826685675)
[[ "$latest" =~ ^[0-9]+$ ]] || { echo "Son derleme numarası alınamadı"; exit 1; }
if (( latest >= number )); then
  number=$((latest + 1))
fi

# Shorebird sürümü: sonradan yama alabilmesi için "flutter build" yerine bununla derlenir.
shorebird release ios --build-name="$version" --build-number="$number" \
  --export-options-plist="$HOME/export_options.plist"

ipas=(build/ios/ipa/*.ipa)
[[ ${#ipas[@]} == 1 && -f "${ipas[0]}" ]] || { echo "Tek bir IPA bekleniyor"; exit 1; }
dir=$(mktemp -d)
unzip -q "${ipas[0]}" 'Payload/*.app/Info.plist' -d "$dir"
plists=("$dir"/Payload/*.app/Info.plist)
plist=${plists[0]}
read_key() { /usr/libexec/PlistBuddy -c "Print :$1" "$plist"; }
[[ "$(read_key CFBundleIdentifier)" == com.grkmcomert.rythmo ]]
[[ "$(read_key CFBundleShortVersionString)" == "$version" ]]
[[ "$(read_key CFBundleVersion)" == "$number" ]]
[[ "$(read_key UIDeviceFamily)" == *1* && "$(read_key UIDeviceFamily)" == *2* ]]
for orientation in Portrait PortraitUpsideDown LandscapeLeft LandscapeRight; do
  read_key 'UISupportedInterfaceOrientations~ipad' | grep -q "UIInterfaceOrientation$orientation$"
done
app-store-connect publish --path "${ipas[0]}"
