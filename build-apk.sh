#!/usr/bin/env bash
# Builds the release APK without Gradle: aapt2 -> javac -> d8 -> zipalign -> apksigner.
# Needs: JDK 17, Android SDK with build-tools;34.0.0 and platforms;android-34.
# Env:
#   ANDROID_HOME       SDK path (default ~/android-sdk)
#   KEYSTORE           keystore path (default ./keystore/mubashir-release.jks)
#   KEYSTORE_ALIAS     key alias (default mubashir)
#   KEYSTORE_PASS_FILE file holding the keystore password (or KEYSTORE_PASS)
set -euo pipefail
cd "$(dirname "$0")"

SDK="${ANDROID_HOME:-$HOME/android-sdk}"
BT="$SDK/build-tools/34.0.0"
PLATFORM="$SDK/platforms/android-34/android.jar"
KS="${KEYSTORE:-$PWD/keystore/mubashir-release.jks}"
ALIAS="${KEYSTORE_ALIAS:-mubashir}"
VERSION_NAME="1.0.0"
VERSION_CODE=1
OUT="build/apk"

if [ ! -f "$PLATFORM" ]; then
  echo "Android platform not found at $PLATFORM (set ANDROID_HOME)" >&2
  exit 1
fi
if [ ! -f "$KS" ]; then
  echo "Keystore not found at $KS (set KEYSTORE)" >&2
  exit 1
fi
if [ -n "${KEYSTORE_PASS_FILE:-}" ]; then
  # apksigner reads passwords sequentially from a file, so keystore and key
  # passwords each need their own copy of the same secret.
  KEY_PASS_FILE="${KEYSTORE_KEY_PASS_FILE:-}"
  if [ -z "$KEY_PASS_FILE" ]; then
    KEY_PASS_FILE="$(mktemp)"
    tr -d '\n' < "$KEYSTORE_PASS_FILE" > "$KEY_PASS_FILE"
    trap 'rm -f "$KEY_PASS_FILE"' EXIT
  fi
  PASS_ARG="--ks-pass file:$KEYSTORE_PASS_FILE --key-pass file:$KEY_PASS_FILE"
else
  PASS_ARG="--ks-pass env:KEYSTORE_PASS --key-pass env:KEYSTORE_PASS"
fi

rm -rf "$OUT" build/res.zip build/gen build/classes build/dex
mkdir -p "$OUT" build/gen build/classes build/dex

echo "== aapt2 compile =="
"$BT/aapt2" compile --dir app/src/main/res -o build/res.zip

echo "== aapt2 link =="
"$BT/aapt2" link \
  -o "$OUT/base.apk" \
  -I "$PLATFORM" \
  --manifest app/src/main/AndroidManifest.xml \
  -R build/res.zip \
  --java build/gen \
  --min-sdk-version 24 \
  --target-sdk-version 34 \
  --version-code "$VERSION_CODE" \
  --version-name "$VERSION_NAME" \
  --auto-add-overlay

echo "== javac =="
javac -source 11 -target 11 -encoding UTF-8 -nowarn \
  -classpath "$PLATFORM" \
  -d build/classes \
  $(find app/src/main/java build/gen -name '*.java')

echo "== d8 =="
"$BT/d8" --lib "$PLATFORM" --min-api 24 --output build/dex \
  $(find build/classes -name '*.class')

echo "== package classes.dex =="
python3 - "$OUT/base.apk" build/dex/classes.dex <<'PY'
import sys, zipfile, shutil, os
apk, dex = sys.argv[1], sys.argv[2]
tmp = apk + ".tmp"
with zipfile.ZipFile(apk) as zin, zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED) as zout:
    for item in zin.infolist():
        zout.writestr(item, zin.read(item.filename))
    zout.write(dex, "classes.dex")
shutil.move(tmp, apk)
print("classes.dex added:", os.path.getsize(dex), "bytes")
PY

echo "== zipalign =="
"$BT/zipalign" -p -f 4 "$OUT/base.apk" "$OUT/aligned.apk"

echo "== sign =="
# shellcheck disable=SC2086
"$BT/apksigner" sign \
  --ks "$KS" --ks-key-alias "$ALIAS" $PASS_ARG \
  --v1-signing-enabled true --v2-signing-enabled true \
  --out "$OUT/mubashir-app-$VERSION_NAME.apk" "$OUT/aligned.apk"

echo "== verify =="
"$BT/apksigner" verify --print-certs "$OUT/mubashir-app-$VERSION_NAME.apk"
"$BT/aapt2" dump badging "$OUT/mubashir-app-$VERSION_NAME.apk" | head -6
ls -la "$OUT/mubashir-app-$VERSION_NAME.apk"
