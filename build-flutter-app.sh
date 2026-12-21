#!/usr/bin/env bash
# Flutter App Build & Publish Automation Script
# Usage: ./build-flutter-app.sh [apk|appbundle|both] [release|debug] [flutter_project_path]

BUILD_MODE="${1:-apk}"
TARGET_MODE="${2:-release}"
PROJECT_PATH="${3:-/opt/tukuk-os/apk/tukuk-os_flutter}"
PUBLIC_DOWNLOADS="/opt/tchat/public/downloads"

# Unset conflicting Android prefs env var to prevent Gradle build service failure
unset ANDROID_PREFS_ROOT

# Determine flutter binary
FLUTTER_BIN="$(which flutter || echo "/snap/bin/flutter")"

echo "===================================="
echo "🚀 Building Flutter app at $PROJECT_PATH ($BUILD_MODE, $TARGET_MODE)..."
echo "===================================="

cd "$PROJECT_PATH" || { echo "✗ Ralat: Direktori $PROJECT_PATH tidak wujud"; exit 1; }

echo "1. Getting pub dependencies..."
"$FLUTTER_BIN" pub get

echo "2. Cleaning previous builds..."
"$FLUTTER_BIN" clean
"$FLUTTER_BIN" pub get

mkdir -p "$PUBLIC_DOWNLOADS"

if [ "$BUILD_MODE" = "apk" ] || [ "$BUILD_MODE" = "both" ]; then
  echo "3. Building APK ($TARGET_MODE)..."
  "$FLUTTER_BIN" build apk --$TARGET_MODE
  if [ -f "build/app/outputs/flutter-apk/app-${TARGET_MODE}.apk" ]; then
    cp "build/app/outputs/flutter-apk/app-${TARGET_MODE}.apk" "$PUBLIC_DOWNLOADS/tchat-${TARGET_MODE}.apk"
    echo "📱 APK copied to $PUBLIC_DOWNLOADS/tchat-${TARGET_MODE}.apk"
  fi
fi

if [ "$BUILD_MODE" = "appbundle" ] || [ "$BUILD_MODE" = "both" ]; then
  echo "4. Building App Bundle ($TARGET_MODE)..."
  "$FLUTTER_BIN` build appbundle --$TARGET_MODE
  if [ -f "build/app/outputs/bundle/${TARGET_MODE}/app-${TARGET_MODE}.aab" ]; then
    cp "build/app/outputs/bundle/${TARGET_MODE}/app-${TARGET_MODE}.aab" "$PUBLIC_DOWNLOADS/tchat-${TARGET_MODE}.aab"
    echo "📦 App Bundle copied to $PUBLIC_DOWNLOADS/tchat-${TARGET_MODE}.aab"
  fi
fi

echo "✅ Pembinaan & Penyalinan ke folder Downloads BERJAYA!"
echo "🌐 Anda boleh cuba test download melalui URL publik (contoh: https://tchat.tukuk.org/downloads/tchat-release.apk)"
