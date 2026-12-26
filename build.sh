#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
export MACOSX_DEPLOYMENT_TARGET=13.0
app="build/PineAwake.app"
mkdir -p build/Tree.iconset "$app/Contents/MacOS" "$app/Contents/Resources"
swiftc Winter.swift Icon.swift -o build/icon
build/icon
iconutil -c icns build/Tree.iconset -o "$app/Contents/Resources/Tree.icns"
cp -R en.lproj zh-Hans.lproj "$app/Contents/Resources/"
cp Info.plist "$app/Contents/"
swiftc -Osize -whole-module-optimization App.swift Language.swift Power.swift Panel.swift TreeButton.swift Winter.swift -o "$app/Contents/MacOS/PineAwake"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
du -sh "$app"
