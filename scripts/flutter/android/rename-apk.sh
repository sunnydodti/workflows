#!/bin/bash
# $1 = apk dir
# $2 = appname
# $3 = suffix (optional, e.g. "-dev", can be empty for stable)
# $4 = version
set -e


if [ -z "$1" ]; then
  echo "reading in base dir ."
  $1="."
fi

if [ -z "$2" ]; then
  echo "reading in base dir ."
  $2="App"
fi

APK_DIR="$1/build/app/outputs/flutter-apk"
APP_NAME=$2

# Build source APK filename: handle optional suffix
# If $3 is empty, no suffix; if provided, include suffix
if [ -n "$3" ]; then
  SIGN_SUFFIX="$3"
else
  SIGN_SUFFIX=""
fi

echo "renaming apks"

echo "renaming $APK_DIR/app-arm64-v8a${SIGN_SUFFIX}-release.apk to $APK_DIR/${APP_NAME}_${4}_arm64-v8a-release.apk"
echo "renaming $APK_DIR/app-armeabi-v7a${SIGN_SUFFIX}-release.apk to $APK_DIR/${APP_NAME}_${4}_armeabi-v7a-release.apk"
echo "renaming $APK_DIR/app-x86_64${SIGN_SUFFIX}-release.apk to $APK_DIR/${APP_NAME}_${4}_x86_64-release.apk"

mv "$APK_DIR/app-arm64-v8a${SIGN_SUFFIX}-release.apk" "$APK_DIR/${APP_NAME}_${4}_arm64-v8a-release.apk"
mv "$APK_DIR/app-armeabi-v7a${SIGN_SUFFIX}-release.apk" "$APK_DIR/${APP_NAME}_${4}_armeabi-v7a-release.apk"
mv "$APK_DIR/app-x86_64${SIGN_SUFFIX}-release.apk" "$APK_DIR/${APP_NAME}_${4}_x86_64-release.apk"