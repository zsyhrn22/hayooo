#!/usr/bin/env bash
set -euo pipefail

export JAVA_HOME="${JAVA_HOME:-$HOME/development/jdk17}"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
export PATH="$HOME/development/flutter/bin:$JAVA_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"

echo "[1/4] Checking Dart formatting..."
dart format --output=none --set-exit-if-changed lib test

echo "[2/4] Running static analysis..."
flutter analyze --fatal-infos

echo "[3/4] Running tests..."
flutter test --coverage

echo "[4/4] Building debug APK..."
flutter build apk --debug

echo "All CI gates passed."
