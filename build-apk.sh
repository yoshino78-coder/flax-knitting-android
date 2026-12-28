#!/usr/bin/env bash
# Gradle を使わず、Android SDK のツールだけでデバッグAPKをビルドする。
# 必要なもの: JDK 17 / Android SDK (platforms;android-34, build-tools;34.0.0)
# 環境変数: JAVA_HOME, ANDROID_HOME（または ANDROID_SDK_ROOT）
set -euo pipefail
cd "$(dirname "$0")"

JAVA_HOME="${JAVA_HOME:-}"
ANDROID_HOME="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
BUILD_TOOLS="$ANDROID_HOME/build-tools/34.0.0"
ANDROID_JAR="$ANDROID_HOME/platforms/android-34/android.jar"
[ -n "$JAVA_HOME" ] && export PATH="$JAVA_HOME/bin:$PATH"
JAVAC="${JAVA_HOME:+$JAVA_HOME/bin/}javac"
KEYTOOL="${JAVA_HOME:+$JAVA_HOME/bin/}keytool"
OUT="${1:-dist/FlaxKnitting.apk}"
WORK="build"
mkdir -p "$WORK" "$(dirname "$OUT")"

echo "== リソースをコンパイル =="
"$BUILD_TOOLS/aapt2" compile --dir app/src/main/res -o "$WORK/res.zip"
"$BUILD_TOOLS/aapt2" link -o "$WORK/unsigned.apk" \
  -I "$ANDROID_JAR" \
  --manifest app/src/main/AndroidManifest.xml \
  -A app/src/main/assets \
  --min-sdk-version 26 --target-sdk-version 34 \
  --version-code 2 --version-name 1.1 \
  "$WORK/res.zip"

echo "== Javaをコンパイル =="
mkdir -p "$WORK/classes"
"$JAVAC" -encoding UTF-8 -source 17 -target 17 -cp "$ANDROID_JAR" -d "$WORK/classes" \
  app/src/main/java/com/yoshino78/flaxknitting/MainActivity.java

echo "== dex化 =="
"$BUILD_TOOLS/d8" --lib "$ANDROID_JAR" --min-api 26 --output "$WORK" \
  $(find "$WORK/classes" -name '*.class')

echo "== classes.dex をAPKへ =="
python3 - "$WORK/unsigned.apk" "$WORK/classes.dex" <<'PY'
import sys, zipfile
apk, dex = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(apk, "a", zipfile.ZIP_DEFLATED) as z:
    z.write(dex, "classes.dex")
PY

echo "== zipalign + 署名（デバッグキー） =="
"$BUILD_TOOLS/zipalign" -f 4 "$WORK/unsigned.apk" "$WORK/aligned.apk"
if [ ! -f "$WORK/debug.keystore" ]; then
  "$KEYTOOL" -genkeypair -keystore "$WORK/debug.keystore" -storepass android \
    -alias androiddebugkey -keypass android -keyalg RSA -keysize 2048 \
    -validity 10000 -dname "CN=Android Debug,O=Android,C=US" >/dev/null 2>&1
fi
"$BUILD_TOOLS/apksigner" sign --ks "$WORK/debug.keystore" \
  --ks-pass pass:android --key-pass pass:android \
  --out "$OUT" "$WORK/aligned.apk"
"$BUILD_TOOLS/apksigner" verify "$OUT"
echo "完成: $OUT"
