#!/bin/sh
# Fabrique build/simulateur/etsly.app pour le simulateur iPhone arm64 (essai local, jamais à publier).
# Faire « make ios » avant. Puis : xcrun simctl install booted build/simulateur/etsly.app
set -e
cd "$(dirname "$0")/.."
D="$PWD/build/simulateur"; rm -rf "$D"; mkdir -p "$D"
rsync -a --exclude dd build/ios/ "$D/projet/"
for x in etsly/libgodot MoltenVK/libMoltenVK; do
  F="$D/projet/${x%/*}.xcframework"; L="${x#*/}.a"
  python3 outils/marque_simulateur.py "$F/ios-arm64/$L" "$F/ios-arm64_x86_64-simulator/$L"
done
# Deux constantes présentes sur iPhone mais absentes du simulateur.
printf '#import <Foundation/Foundation.h>\nNSString *const MTLIOErrorDomain = @"MTLIOErrorDomain";\nNSString *const MTLTensorDomain = @"MTLTensorDomain";\n' > "$D/manque.m"
xcrun -sdk iphonesimulator clang -c -arch arm64 -target arm64-apple-ios15.0-simulator "$D/manque.m" -o "$D/manque.o"
# Xcode coupe les réglages aux espaces : le fichier est posé dans un chemin sans espace.
O=$(mktemp -d)/manque.o; cp "$D/manque.o" "$O"
xcodebuild -project "$D/projet/etsly.xcodeproj" -scheme etsly -configuration Debug -sdk iphonesimulator -arch arm64 ONLY_ACTIVE_ARCH=NO \
  -derivedDataPath "$D/dd" CODE_SIGNING_ALLOWED=NO OTHER_LDFLAGS="\$(inherited) $O" build > "$D/journal.txt" 2>&1 || { grep -E "error:|Undefined" "$D/journal.txt"; exit 1; }
cp -R "$D/dd/Build/Products/Debug-iphonesimulator/etsly.app" "$D/"
codesign -s - --force --deep "$D/etsly.app" 2>/dev/null
rm -rf "$D/dd" "$D/projet"
echo "$D/etsly.app"
