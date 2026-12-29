#!/bin/sh
set -eu

ROOT="$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)"
APP="$ROOT/bsqlite Studio.app"
BLOOD_BIN="${BLOOD_BIN:-$HOME/.blood/bin/blood}"

cd "$ROOT"
"$BLOOD_BIN" check
"$BLOOD_BIN" lint
"$BLOOD_BIN" test
"$BLOOD_BIN" build bsqlite_studio.main -o "$ROOT/bsqlite-studio"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

cp "$ROOT/bsqlite-studio" "$APP/Contents/MacOS/bsqlite-studio"
chmod +x "$APP/Contents/MacOS/bsqlite-studio"
cp "$ROOT/assets/BSqliteStudio.icns" "$APP/Contents/Resources/BSqliteStudio.icns"
cp "$ROOT/assets/app-icon-64.rgba" "$APP/Contents/Resources/app-icon-64.rgba"

cat > "$APP/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleDisplayName</key>
    <string>bsqlite Studio</string>
    <key>CFBundleExecutable</key>
    <string>bsqlite-studio</string>
    <key>CFBundleIconFile</key>
    <string>BSqliteStudio.icns</string>
    <key>CFBundleIdentifier</key>
    <string>dev.blood.bsqlite-studio</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>bsqlite Studio</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>0.1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>15.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

codesign --force --deep --sign - "$APP"
echo "Built $APP"
