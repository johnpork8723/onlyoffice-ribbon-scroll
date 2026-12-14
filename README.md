# Ribbon tab scrolling for ONLYOFFICE Desktop Editors (unofficial)

Scroll the mouse wheel over the ribbon's row of tabs to switch tabs, like in Word. Works in all the editors: Documents, Spreadsheets, Presentations, PDF and Diagrams.

> This is an independent community add-on. It is not made or endorsed by ONLYOFFICE.

## What it does

- Point at the row of tabs (Home, Insert, Layout...) and scroll down for the next tab, up for the previous one
- Skips the File tab and hidden tabs, and stops at the first and last tab
- Ignores tiny touchpad nudges and inertia, so it doesn't fly through tabs
- Sideways scrolling still moves the tab row when the window is narrow

## Requirements

- Linux
- ONLYOFFICE Desktop Editors installed as a **Flatpak** (`org.onlyoffice.desktopeditors`)
- Developed for version **10.0.0** on x86_64

## Install

1. Download `onlyoffice-ribbon-scroll.sh`.
2. Close ONLYOFFICE.
3. In a terminal, go to the folder with the file (usually `cd ~/Downloads`) and run:

   ```bash
   sudo bash onlyoffice-ribbon-scroll.sh
   ```

4. Open ONLYOFFICE and scroll over the tabs.

If you installed ONLYOFFICE only for your own user (`flatpak install --user`), run the command without `sudo`.

## Remove

Close ONLYOFFICE, then run:

```bash
sudo bash onlyoffice-ribbon-scroll.sh remove
```

## After an ONLYOFFICE update

An update removes it. Run the install command again. A newer ONLYOFFICE version may also break it.

## What the script changes

In the installed app's folder for each editor, it:

- adds one file, `ribbon-wheel.js`
- adds one line to `index.html` (and `index_loader.html` if present) to load it

`remove` takes those lines out again and deletes the files, leaving the pages as they were. The script itself downloads nothing. Please read it before running it, as you should with any script that uses `sudo`.

It is independent of the mini toolbar add-on (a separate project): you can install either one, or both.

## Limits

- With the ribbon collapsed, wheel switching does nothing until a tab panel is open
- Tested only on the author's Flatpak install; other install types are untested

## Problems

Open an issue and include your ONLYOFFICE version (`flatpak info org.onlyoffice.desktopeditors`), your Linux distribution, and what happened.

## Credits and license

The code was written with Claude, an AI model made by Anthropic.

Licensed under the [GNU AGPL v3.0](LICENSE). Provided as is, without warranty.
