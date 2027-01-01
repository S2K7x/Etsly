#!/bin/sh
# Installe build/android/etsly.apk et l'ouvre : sh outils/android_essai.sh [appareil]   (liste : adb devices)
cd "$(dirname "$0")/.."
ADB="${ANDROID_HOME:-$HOME/Library/Android/sdk}/platform-tools/adb"
[ -n "$1" ] && ADB_APPAREIL="-s $1"
a() { "$ADB" $ADB_APPAREIL "$@"; }
"$ADB" start-server >/dev/null 2>&1
a wait-for-device
a install -r build/android/etsly.apk | grep -q Success || { echo "Installation ratée"; exit 1; }
a shell monkey -p app.etsly.beta -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
sleep 8
[ -n "$(a shell pidof app.etsly.beta)" ] && echo "Etsly est ouvert" || { echo "Etsly s'est fermé"; exit 1; }
