#!/data/user/0/ai.antigem/files/usr/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

ANDROID_JAR="/data/user/0/ai.antigem/files/usr/tmp/android-33.jar"
AAPT2="/data/user/0/ai.antigem/files/usr/bin/aapt2"
JAVAC="/data/user/0/ai.antigem/files/usr/bin/javac"
D8="/data/user/0/ai.antigem/files/usr/bin/d8"
APKSIGNER="/data/user/0/ai.antigem/files/usr/bin/apksigner"
ZIPALIGN="/data/user/0/ai.antigem/files/usr/bin/zipalign"
KEYSTORE="/data/user/0/ai.antigem/files/home/projects/ChessBot/keystore/debug.keystore"

BUILD=build
rm -rf "$BUILD"
mkdir -p "$BUILD/gen" "$BUILD/classes" "$BUILD/apk" "$BUILD/obj"

echo "==> Compile resources"
"$AAPT2" compile --dir app/src/main/res -o "$BUILD/res.zip"

echo "==> Link resources"
"$AAPT2" link -I "$ANDROID_JAR" \
  --manifest app/src/main/AndroidManifest.xml \
  --java "$BUILD/gen" \
  -o "$BUILD/apk/base.apk" \
  "$BUILD/res.zip"

echo "==> Compile Java"
find app/src/main/java "$BUILD/gen" -name "*.java" > "$BUILD/sources.txt"
"$JAVAC" -source 1.8 -target 1.8 -classpath "$ANDROID_JAR" -d "$BUILD/classes" @"$BUILD/sources.txt"

echo "==> Dex"
find "$BUILD/classes" -name "*.class" > "$BUILD/classes.txt"
"$D8" --lib "$ANDROID_JAR" --output "$BUILD/apk" @"$BUILD/classes.txt"

echo "==> Package APK"
cd "$BUILD/apk"
# base.apk already has manifest/resources; add dex
cp base.apk linkctrl-unaligned.apk
zip -q -u linkctrl-unaligned.apk classes.dex
cd ../..

if [ -x "$ZIPALIGN" ]; then
  echo "==> Zipalign"
  "$ZIPALIGN" -f 4 "$BUILD/apk/linkctrl-unaligned.apk" "$BUILD/apk/linkctrl-unsigned.apk"
else
  cp "$BUILD/apk/linkctrl-unaligned.apk" "$BUILD/apk/linkctrl-unsigned.apk"
fi

echo "==> Sign"
"$APKSIGNER" sign --ks "$KEYSTORE" --ks-pass pass:android --key-pass pass:android --out "$BUILD/LINKCTRL.apk" "$BUILD/apk/linkctrl-unsigned.apk"

echo "==> Done"
ls -lh "$BUILD/LINKCTRL.apk"
