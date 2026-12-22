#!/usr/bin/env bash
# Startet den Durchlauf auf einem laufenden Android-Emulator.
#
# firebase-tools 16 braucht Java 25, Gradle und die Android-Werkzeuge laufen
# mit Java 21. Deshalb gilt Java 25 nur für die Firebase-Emulatoren. In CI setzt
# actions/setup-java beide Variablen; ohne sie zählt das Java der Umgebung.
set -uo pipefail
cd "$(dirname "$0")/.."

device="${DEVICE:-emulator-5554}"
apk=build/app/outputs/flutter-apk/app-debug.apk
logs=build/integration-logs
android_java="${JAVA_HOME_21_X64:-${JAVA_HOME:-}}"
firebase_java="${JAVA_HOME_25_X64:-${JAVA_HOME:-}}"
mkdir -p "$logs" build/screenshots

if [ ! -f "$apk" ]; then
  echo "$apk fehlt. Erst bauen: flutter build apk --debug --target integration_test/app_test.dart" >&2
  exit 1
fi

adb -s "$device" logcat -G 16M || true
adb -s "$device" logcat -c || true

drive="JAVA_HOME='$android_java' flutter drive --driver=test_driver/integration_test.dart"
drive+=" --target=integration_test/app_test.dart --use-application-binary=$apk -d $device"

JAVA_HOME="$firebase_java" PATH="${firebase_java:+$firebase_java/bin:}$PATH" \
  timeout 25m firebase emulators:exec --only auth,firestore,storage --project demo-platepal "$drive" \
  2>&1 | tee "$logs/ausgabe.log"
status=${PIPESTATUS[0]}

if [ "$status" -ne 0 ]; then
  echo "Durchlauf gescheitert ($status), sammle Protokolle." >&2
  timeout 60 adb -s "$device" logcat -d -v time > "$logs/logcat.log" || true
  grep -E 'flutter|AndroidRuntime|FATAL|ActivityManager|com\.platepal|Firestore|Firebase|Storage' \
    "$logs/logcat.log" | tail -n 1500 > "$logs/logcat-auszug.log" || true
  # Zeigt auch Systemdialoge, die in den Fotos aus der App fehlen.
  timeout 60 adb -s "$device" exec-out screencap -p > build/screenshots/zz-ende.png || true
  cp ./*-debug.log "$logs/" 2>/dev/null || true
fi
exit "$status"
