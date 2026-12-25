# Sticky Notes

Paper sticky notes that float above everything on your screen. Press a shortcut and they appear over whatever you are doing. Press it again and they are gone.

![Sticky notes on a desktop](docs/notes.png)

## Install

Download the file for your computer into **Downloads**, then run its command. To update, do the same again. Your notes and shortcuts are kept.

| Computer | File | Needs |
|---|---|---|
| Mac | [`install-sticky-notes-mac.sh`](install-sticky-notes-mac.sh) | macOS 13 or newer, and Apple's free Command Line Tools (the installer asks for them) |
| Windows | [`install-sticky-notes-windows.ps1`](install-sticky-notes-windows.ps1) | 64-bit Windows 10 or 11 |
| Linux | [`install-sticky-notes-linux.sh`](install-sticky-notes-linux.sh) | 64-bit desktop, X11 recommended |

On GitHub, open the file and press the download button (**Download raw file**).

**Mac**, in Terminal:

```bash
bash ~/Downloads/install-sticky-notes-mac.sh
```

**Windows**, in PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File "$HOME\Downloads\install-sticky-notes-windows.ps1"
```

**Linux**, in a terminal:

```bash
bash ~/Downloads/install-sticky-notes-linux.sh
```

The Windows and Linux installers also download the app engine (Electron, about 130 MB) and check that it arrived intact.

## Shortcuts

All of these can be changed under **Customize shortcuts…** in the menu of the sticky note icon.

| | Mac | Windows and Linux |
|---|---|---|
| Show or hide notes | ⇧⌘0 | Ctrl+Shift+9 |
| New note | ⇧↩ | Shift+Enter |
| New note for the selected word | ⇧↩ | Shift+Enter |
| Throw note away | ⇧⌫ | Shift+Backspace |
| Undo, redo | ⌘Z, ⌃Y | Ctrl+Z, Ctrl+Y |
| Previous, next note in the pile | ⇧⌘←, ⇧⌘→ | Ctrl+Shift+←, Ctrl+Shift+→ |
| Go round overlapping notes | ⇧↑, ⇧↓ | Shift+↑, Shift+↓ |
| Move a pile from anywhere | ⇧ + drag | Shift + drag |
| Pull off one note | ⇧⌘ + drag | Ctrl+Shift + drag |
| Line over the selected words | ⇧I | Shift+I |
| Fade the selected line | ⇧O | Shift+O |
| Cross off the current line | ⌘↩ | Ctrl+Enter |
| Type in the app behind, and back | ⇧⌘↓, ⇧⌘↑ | Ctrl+Shift+↓, Ctrl+Shift+↑ |

## Good to know

- Type `*` at the start of a line for a to-do dot. Click it to fade the line, double-click it to draw a line over it.
- Double-click a word that has its own note to hide or show that note.
- Drag the bottom left corner to change the size. Drop one note on another to stack them.
- The calendar and clock buttons show when the note was made, as a date or as "2 days ago".

## Your notes

Notes stay on your computer and are not sent anywhere or synced. They are saved as you type, in:

- Mac: `~/Library/Application Support/Paper Notes/notes.json`
- Windows: `%APPDATA%\Sticky Notes\notes.json`
- Linux: `~/.config/Sticky Notes/notes.json`

`notes-backup.json` next to it holds the notes as they were when the app last started. If the notes file is ever damaged, it is put aside and the backup is opened.

## Known limits

- The Windows version has only been checked with a simulated install so far, not on a real PC.
- On Linux, Wayland limits floating windows and shortcuts. Some window managers put full-screen apps above the notes.
- Phones, tablets and Chromebooks are not supported.

## Changing the app

- `mac/notes.src.html` is the notes themselves, shared by all three versions.
- `mac/main.m` is the Mac app around them, and `desktop/` is the Windows and Linux one.
- After a change, run both, in this order, to make the installers again:

```bash
python3 mac/build.py && python3 desktop/build.py
```

`tests/random-use.js` uses the app at random and checks that no note is lost.

The handwriting is a reduced copy of the Nanum Pen Script font, under the [SIL Open Font License](mac/build/font-license.txt).
