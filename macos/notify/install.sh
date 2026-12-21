#!/bin/zsh
# Build app/ into ~/Applications/AutoFlow.app and link notify into ~/.local/bin. Re-run after editing app/.
# Builds for this Mac's architecture (arm64 or x86_64); needs the Xcode command line tools.
set -e
DIR=${0:A:h}
app=$HOME/Applications/AutoFlow.app
tmp=$(mktemp -d)
mkdir -p $tmp/AutoFlow.app/Contents/{MacOS,Resources}
# Without -target the minimum macOS is the build machine's own version
swiftc -O -target $(uname -m)-apple-macos11 -o $tmp/AutoFlow.app/Contents/MacOS/AutoFlow $DIR/app/main.swift

# Icon: the avatar as a 1024 rounded square, scaled into an iconset, packed into icns
set=$tmp/AutoFlow.iconset; mkdir $set
swift $DIR/app/icon.swift $DIR/app/avatar.png $tmp/icon.png
for s in 16 32 128 256 512; do
  sips -z $s $s $tmp/icon.png --out $set/icon_${s}x${s}.png >/dev/null
  sips -z $((s*2)) $((s*2)) $tmp/icon.png --out $set/icon_${s}x${s}@2x.png >/dev/null
done
iconutil -c icns $set -o $tmp/AutoFlow.app/Contents/Resources/AutoFlow.icns

cat > $tmp/AutoFlow.app/Contents/Info.plist <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleIdentifier</key><string>net.zoly.autoflow</string>
  <key>CFBundleName</key><string>AutoFlow</string>
  <key>CFBundleDisplayName</key><string>AutoFlow</string>
  <key>CFBundleExecutable</key><string>AutoFlow</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>CFBundleIconFile</key><string>AutoFlow</string>
  <key>LSMinimumSystemVersion</key><string>11.0</string>
  <key>LSUIElement</key><true/>
</dict>
</plist>
PLIST
codesign --force --sign - $tmp/AutoFlow.app

mkdir -p $HOME/Applications
rm -rf $app
mv $tmp/AutoFlow.app $app
rm -rf $tmp
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f $app
mkdir -p $HOME/.local/bin
ln -sf $DIR/notify $HOME/.local/bin/notify
echo "installed $app and ~/.local/bin/notify"
