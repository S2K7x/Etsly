#!/bin/sh
# sh outils/exporte.sh web|ios|android
set -e
cd "$(dirname "$0")/.."
P=$1; D=build/$P; mkdir -p "$D"; touch build/.gdignore
case $P in
web) sh outils/godot.sh 200 --headless --path . --export-release web "$D/index.html"
     ls -la "$D"; for f in "$D"/*.wasm "$D"/*.pck "$D"/*.js; do printf '%s %s Mo compressé\n' "$f" "$(gzip -c "$f" | wc -c | awk '{printf "%.1f",$1/1048576}')"; done ;;
ios) sh outils/godot.sh 300 --headless --path . --export-debug ios "$D/etsly.ipa"
     # Le jeu n'a ni caméra ni photos : Godot écrit quand même ces demandes, vides, qu'Apple refuse.
     # Le micro garde un texte : le moteur contient la fonction, même si le jeu ne s'en sert pas.
     for CLE in NSCameraUsageDescription NSPhotoLibraryUsageDescription; do
       /usr/libexec/PlistBuddy -c "Delete :$CLE" "$D/etsly/etsly-Info.plist" 2>/dev/null || true
     done
     grep -A1 UsageDescription "$D/etsly/etsly-Info.plist" | grep -q '<string></string>' && { echo "Autorisation iPhone sans texte"; exit 1; }
     # Équipe Apple lue dans le certificat de ce Mac, écrite seulement dans build/ : le dépôt est public.
     EQUIPE=$(security find-certificate -c "Apple Development" -p 2>/dev/null | openssl x509 -noout -subject -nameopt multiline 2>/dev/null | sed -n 's/.*organizationalUnitName *= *//p')
     if [ -n "$EQUIPE" ]; then sed -i '' "s/0000000000/$EQUIPE/g" "$D/etsly.xcodeproj/project.pbxproj"; echo "Équipe Apple : réglée"
     else echo "Équipe Apple : à choisir dans Xcode"; fi
     # Le modèle Godot du simulateur n'existe qu'en x86_64 : on compile aussi pour un vrai iPhone (sans signature).
     for CIBLE in "iphoneos arm64" "iphonesimulator x86_64"; do
       set -- $CIBLE
       printf '%s : ' "$1"
       xcodebuild -project "$D/etsly.xcodeproj" -scheme etsly -configuration Debug -sdk $1 -arch $2 ONLY_ACTIVE_ARCH=NO -derivedDataPath "$D/dd" CODE_SIGNING_ALLOWED=NO build 2>&1 | grep -E '^\*\* BUILD|error:' | tee "$D/resultat.txt"
       grep -q 'BUILD SUCCEEDED' "$D/resultat.txt" || exit 1
     done ;;
android)
     # Réglages Godot à part, dans build/ : ceux de l'utilisateur ne changent pas.
     J=${JAVA_HOME:-/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home}
     K=${ANDROID_HOME:-$HOME/Library/Android/sdk}
     [ -x "$J/bin/java" ] && [ -d "$K/build-tools" ] || { echo "Java ou les outils Android manquent ($J, $K)"; exit 1; }
     M="$PWD/build/maison"; G="$M/Library/Application Support/Godot"; mkdir -p "$G"
     ln -sfn "$HOME/Library/Application Support/Godot/export_templates" "$G/export_templates"
     [ -f build/essai.keystore ] || "$J/bin/keytool" -genkeypair -keyalg RSA -keysize 2048 -validity 10000 -alias androiddebugkey -keypass android -storepass android -dname "CN=Essai" -keystore build/essai.keystore 2>/dev/null
     cat > "$G/editor_settings-4.7.tres" <<FIN
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/java_sdk_path = "$J"
export/android/android_sdk_path = "$K"
export/android/debug_keystore = "$PWD/build/essai.keystore"
export/android/debug_keystore_user = "androiddebugkey"
export/android/debug_keystore_pass = "android"
FIN
     rm -f "$D/etsly.apk"
     HOME="$M" sh outils/godot.sh 300 --headless --path . --export-debug android "$D/etsly.apk"
     [ -s "$D/etsly.apk" ] || exit 1
     ls -l "$D/etsly.apk" ;;
esac
