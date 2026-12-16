#!/bin/sh
# Builds Bileg.app (ad-hoc signed) without Xcode.
set -e
cd "$(dirname "$0")"
swift build -c release
rm -rf Bileg.app
mkdir -p Bileg.app/Contents/MacOS
cp "$(swift build -c release --show-bin-path)/Bileg" Bileg.app/Contents/MacOS/Bileg
cat > Bileg.app/Contents/Info.plist <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>io.github.4nand1.bileg</string>
<key>CFBundleName</key><string>Bileg</string>
<key>CFBundleExecutable</key><string>Bileg</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.1.0</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>LSUIElement</key><true/>

</dict></plist>
PLIST
codesign --force -s - Bileg.app
echo "Built Bileg.app"
