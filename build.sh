#!/bin/sh
# Builds "Coffee Cup.app" into ~/Applications. Needs the Xcode Command Line Tools.
set -e
cd "$(dirname "$0")"
APP="${1:-$HOME/Applications/Coffee Cup.app}"
SDK_FLAG=""
[ -n "$COFFEECUP_SDK" ] && SDK_FLAG="-sdk $COFFEECUP_SDK"

# Icon: draw the 1024px PNG, then pack every size into an .icns
mkdir -p build/AppIcon.iconset
xcrun swiftc $SDK_FLAG icon.swift -o build/makeicon
build/makeicon build/icon_1024.png
for s in 16 32 128 256 512; do
  sips -z $s $s build/icon_1024.png --out build/AppIcon.iconset/icon_${s}x${s}.png >/dev/null
  d=$((s * 2))
  sips -z $d $d build/icon_1024.png --out build/AppIcon.iconset/icon_${s}x${s}@2x.png >/dev/null
done
iconutil -c icns build/AppIcon.iconset -o build/AppIcon.icns

mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp Info.plist "$APP/Contents/Info.plist"
cp build/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
rm -f "$APP/Contents/Resources/main.swift"
xcrun swiftc $SDK_FLAG -O main.swift -o "$APP/Contents/MacOS/CoffeeCup"
codesign --force -s - "$APP"
touch "$APP"
echo "BUILT $APP"
