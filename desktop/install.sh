#!/bin/bash
# Puts Sticky Notes on this Linux computer, for the current user only.
set -e
[ "$(uname)" = Linux ] || { echo "This installer is for Linux."; exit 1; }
case "$(uname -m)" in
  x86_64) KIND=linux-x64; SUM=@linux-x64@;;
  aarch64|arm64) KIND=linux-arm64; SUM=@linux-arm64@;;
  *) echo "Sticky Notes needs a 64-bit computer."; exit 1;;
esac
for t in curl unzip; do command -v $t >/dev/null || { echo "Please install $t first, then run this again."; exit 1; }; done
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
APP="$DATA/sticky-notes-app"
if [ -e "$APP" ] && [ ! -e "$APP/resources/app/notes.html" ]; then echo "Something else is already in $APP. Move it away and run this again."; exit 1; fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
echo "Downloading the app engine (about 125 MB)..."
curl -fL --progress-bar -o "$TMP/engine.zip" "https://github.com/electron/electron/releases/download/v@V@/electron-v@V@-$KIND.zip"
echo "$SUM  $TMP/engine.zip" | sha256sum -c --quiet || { echo "The download was damaged. Run this again."; exit 1; }
echo "Installing..."
unzip -q "$TMP/engine.zip" -d "$TMP/app"
rm -f "$TMP/app/resources/default_app.asar"
mkdir -p "$TMP/app/resources/app"
base64 -d <<'END_OF_PART' | tar -xz -C "$TMP/app/resources/app"
@DATA@
END_OF_PART
mv "$TMP/app/electron" "$TMP/app/sticky-notes"
# Some systems block the engine's own sandbox for apps installed without root. The app only opens its own page, so it can run without it there.
FLAG=""; unshare -Ur true 2>/dev/null || FLAG=" --no-sandbox"
if pkill -f "^$APP/sticky-notes"; then sleep 1; fi
mkdir -p "$DATA/applications"
rm -rf "$APP"
mv "$TMP/app" "$APP"
cat > "$DATA/applications/sticky-notes.desktop" <<END
[Desktop Entry]
Type=Application
Name=Sticky Notes
Comment=Sticky notes on top of everything
Exec="$APP/sticky-notes"$FLAG
Icon=$APP/resources/app/icon.png
Categories=Utility;
END
nohup "$APP/sticky-notes"$FLAG >/dev/null 2>&1 &
echo "Done. Sticky Notes is running: press Ctrl+Shift+9 in any app."
if [ "$XDG_SESSION_TYPE" = wayland ]; then echo "Note: this desktop uses Wayland, which limits floating windows and shortcuts. For the full experience, choose an X11/Xorg session when you log in."; fi
