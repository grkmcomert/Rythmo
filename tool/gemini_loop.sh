#!/usr/bin/env bash
# Gemini çevirisi + incelemesi: günlük kota dolunca bekler, kaldığı yerden devam eder, tüm diller REVIEWED olunca durur.
#   GEMINI_KEYS_FILE=anahtarlar.txt bash tool/gemini_loop.sh
# Anahtar dosyası depoya konmaz (her satırda bir anahtar). Kota her gün yaklaşık 11:00'de (İstanbul) sıfırlanır.
cd "$(dirname "$0")/.." || exit 1
DART=${DART:-dart}
TOTAL=31
export GEMINI_MODELS=${GEMINI_MODELS:-gemini-3-flash-preview,gemini-3.5-flash,gemini-3.8-flash,gemini-3.7-flash,gemini-3.1-flash-lite,gemma-4-31b-it,gemma-4-26b-a4b-it,gemini-flash-lite-latest,gemini-2.5-flash-lite}
while true; do
  "$DART" tool/gemini_translate.dart run all --workers="${WORKERS:-8}"
  done_n=$(ls i18n/work/*/REVIEWED 2>/dev/null | wc -l)
  echo "[döngü] $(date +%H:%M) incelenen dil: $done_n/$TOTAL"
  if [ "$done_n" -ge "$TOTAL" ]; then
    echo "[döngü] hepsi tamam"
    break
  fi
  echo "[döngü] 25 dk sonra yeniden denenecek (kota sıfırlanması bekleniyor)"
  sleep 1500
done
