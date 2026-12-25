"""Makes notes.html (the page inside the Mac app) and the installer, from notes.src.html and main.m."""
import base64,pathlib
H=pathlib.Path(__file__).parent
font=base64.b64encode((H/'build/font.woff2').read_bytes()).decode()
s=(H/'notes.src.html').read_text().replace('@FONT@',font)
(H/'notes.html').write_text(s)
plist='''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Sticky Notes</string>
<key>CFBundleIconFile</key><string>icon</string>
<key>CFBundleIdentifier</key><string>local.paper-notes</string>
<key>CFBundleExecutable</key><string>StickyNotes</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>2.2.1</string>
<key>CFBundleVersion</key><string>23</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>LSUIElement</key><true/>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
'''
def doc(name,text):
    assert 'END_OF_PART' not in text
    return f"cat > \"$NEW/{name}\" <<'END_OF_PART'\n{text.rstrip()}\nEND_OF_PART\n"
icon=base64.encodebytes((H/'build/icon.png').read_bytes()).decode()
sh='''#!/bin/bash
# Builds the Sticky Notes app on this Mac and puts it in your own Applications folder.
set -e
[ "$(uname)" = Darwin ] || { echo "This installer is for a Mac."; exit 1; }
if [ "$(sw_vers -productVersion | cut -d. -f1)" -lt 13 ]; then echo "Sticky Notes needs macOS 13 or newer."; exit 1; fi
if ! xcode-select -p >/dev/null 2>&1; then
  echo "Your Mac needs Apple's free Command Line Tools first."
  echo "Click Install in the window that opens, wait for it to finish, then run this same command again."
  xcode-select --install || true
  exit 1
fi
APP="$HOME/Applications/Sticky Notes.app"
OLD="$HOME/Applications/Paper Notes.app"
ours() { [ "$(defaults read "$1/Contents/Info" CFBundleIdentifier 2>/dev/null)" = local.paper-notes ]; }
if [ -e "$APP" ] && ! ours "$APP"; then
  echo "The first Sticky notes app (the one installed from Claude) is still here:"
  echo "  $APP"
  echo "Quit it, drag it to the Trash, then run this same command again. Nothing was changed."
  open -R "$APP" || true
  exit 1
fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
NEW="$TMP/Sticky Notes.app/Contents"
mkdir -p "$NEW/MacOS" "$NEW/Resources"
'''+doc('Info.plist',plist)+doc('Resources/notes.html',s)+doc('main.m',(H/'main.m').read_text())+doc('icon.txt',icon)+'''echo "Building Sticky Notes..."
xcrun clang -fobjc-arc -O2 -mmacosx-version-min=13.0 -framework Cocoa -framework WebKit -framework Carbon -o "$NEW/MacOS/StickyNotes" "$NEW/main.m"
make_icon() {
  local set="$TMP/icon.iconset"; mkdir "$set" && base64 --decode < "$NEW/icon.txt" > "$TMP/icon.png" || return 1
  for n in 16 32 128 256; do
    sips -z $n $n "$TMP/icon.png" --out "$set/icon_${n}x${n}.png" >/dev/null || return 1
    sips -z $((n*2)) $((n*2)) "$TMP/icon.png" --out "$set/icon_${n}x${n}@2x.png" >/dev/null || return 1
  done
  iconutil -c icns -o "$NEW/Resources/icon.icns" "$set"
}
make_icon || echo "(The app icon could not be made. The app still works.)"
rm "$NEW/main.m" "$NEW/icon.txt"
codesign --force --sign - "$TMP/Sticky Notes.app"
for name in PaperNotes StickyNotes; do if pkill -x "$name"; then sleep 1; fi; done
mkdir -p "$HOME/Applications"
rm -rf "$APP"
mv "$TMP/Sticky Notes.app" "$APP"
if [ -e "$OLD" ] && ours "$OLD"; then rm -rf "$OLD"; fi
touch "$APP"
open "$APP"
echo "Done. Sticky Notes is running: press Command+Shift+0 in any app."
'''
(H/'../install-sticky-notes-mac.sh').write_text(sh)
