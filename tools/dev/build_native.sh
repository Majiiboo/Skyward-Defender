#!/usr/bin/env bash
# Builds Starhold's own Android plugin (android_plugin/, Kotlin) and copies the .aar into
# res://addons/starhold_native/bin/ where the export plugin hands it to Godot's Gradle build.
# Run from the project root:  bash tools/dev/build_native.sh
# Needs JDK 17 (the one Godot exports with) and the Android SDK; the first run downloads Gradle 8.11.1 and the
# Android Gradle Plugin / Kotlin libraries into ~/.gradle (MOTION-STANDARD.md section 5, REVIEW-motion-phase7.md).
set -e
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
export JAVA_HOME="${JAVA_HOME:-C:/Users/rudyd/android-build/jdk/jdk-17.0.21.1+2}"
export ANDROID_HOME="${ANDROID_HOME:-C:/Users/rudyd/AppData/Local/Android/Sdk}"
cd "$ROOT/android_plugin"
printf 'sdk.dir=%s\n' "$(echo "$ANDROID_HOME" | sed 's#\\#/#g')" > local.properties
./gradlew.bat --no-daemon :plugin:assembleRelease
mkdir -p "$ROOT/addons/starhold_native/bin"
cp plugin/build/outputs/aar/plugin-release.aar "$ROOT/addons/starhold_native/bin/StarholdNative.aar"
echo "BUILT addons/starhold_native/bin/StarholdNative.aar"
