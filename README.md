# 🗒️ Sticky Notes

Paper sticky notes that float on top of everything on your computer. Press a shortcut and they appear over whatever you are doing. Press it again and they are gone.

![Three sticky notes on a desktop](docs/notes.png)

## Install

### Mac (macOS 13 or newer)

1. Open [install-sticky-notes-mac.sh](install-sticky-notes-mac.sh) and click the download button at the top right of the file.
2. Open **Terminal** (press `⌘ Space` and type `Terminal`), paste this and press Enter:

   ```bash
   bash ~/Downloads/install-sticky-notes-mac.sh
   ```

3. If your Mac asks to install Apple's free Command Line Tools, click **Install**, wait for it to finish, then do step 2 again.

When it says **Done**, press **⇧⌘0** (Shift, Command and zero) to show or hide your notes.

### Windows (64-bit Windows 10 or 11)

This version has not been tested on a real PC yet.

1. Open [install-sticky-notes-windows.ps1](install-sticky-notes-windows.ps1) and click the download button at the top right of the file.
2. Open **PowerShell** from the Start menu, paste this and press Enter:

   ```powershell
   powershell -ExecutionPolicy Bypass -File "$HOME\Downloads\install-sticky-notes-windows.ps1"
   ```

When it says **Done**, press **Ctrl+Shift+9** to show or hide your notes.

### Linux (64-bit, works best on X11)

1. Open [install-sticky-notes-linux.sh](install-sticky-notes-linux.sh) and click the download button at the top right of the file.
2. Open a terminal, paste this and press Enter:

   ```bash
   bash ~/Downloads/install-sticky-notes-linux.sh
   ```

When it says **Done**, press **Ctrl+Shift+9** to show or hide your notes.

**To update**, delete the old installer from Downloads and do the same steps again. Your notes are kept.

## How it works

<img src="docs/flip.gif" align="right" width="260" alt="Flipping through a pile of notes">

- **Write:** click a note and type. It saves by itself.
- **New note:** press Shift+Enter.
- **Flip through the pile:** click the folded corner or the small arrows.
- **Buttons:** point at a note to see them: date, days ago, color, throw away and new.
- **Move:** hold Shift and drag the note.
- **Resize:** drag the bottom left corner.
- **Stack:** drop one note on another.
- **To-do dot:** type `*` at the start of a line. Click the dot to fade the line, double-click it to cross it off.
- **Note for a word:** select the word and press Shift+Enter. Double-click the word to hide or show its note.

<br clear="right">

## Shortcuts

| | Mac | Windows and Linux |
|---|---|---|
| Show or hide notes | ⇧⌘0 | Ctrl+Shift+9 |
| New note | ⇧↩ | Shift+Enter |
| Throw note away | ⇧⌫ | Shift+Backspace |
| Undo / redo | ⌘Z / ⌃Y | Ctrl+Z / Ctrl+Y |
| Previous / next note in the pile | ⇧⌘← / ⇧⌘→ | Ctrl+Shift+← / → |
| Jump to the note on the left / right | ⇧⌥← / ⇧⌥→ | Shift+Alt+← / → |
| Go through overlapping notes | ⇧↑ / ⇧↓ | Shift+↑ / ↓ |
| Make the note bigger / smaller | ⇧⌘+ / ⇧⌘- | Ctrl+Shift+Plus / Minus |
| Move the note | ⌃⌘ + arrows | Alt + arrows |
| Pull one note off the pile | ⇧⌘ + drag | Ctrl+Shift + drag |
| Cross off selected words | ⇧I | Shift+I |
| Fade the line | ⇧O | Shift+O |
| Switch between the notes and the app behind | ⇧⌘↓ or ⇧⌘↑ | Ctrl+Shift+↓ or ↑ |

To change them, click the sticky note icon (top of the screen on a Mac, near the clock on Windows and Linux) and choose **Customize shortcuts…**

## If something goes wrong

- **The shortcut does nothing:** click the sticky note icon and choose **Restart Sticky Notes**. If there is no icon, the app is not running. Open **Sticky Notes** like any other app.
- **"No such file" when installing:** the installer is not in Downloads, or is named something like `install-sticky-notes-mac (1).sh`. Delete it and download it again.
- **You can't find a note:** click the sticky note icon and choose **Bring all notes together**.

Your notes are only saved on your own computer and are never sent anywhere.

## Changing the code

The notes are in `mac/notes.src.html`, the Mac app in `mac/main.m`, and the Windows and Linux app in `desktop/`. To make the installers again:

```bash
python3 mac/build.py && python3 desktop/build.py
```

The handwriting font is Nanum Pen Script, under the [SIL Open Font License](mac/build/font-license.txt).
