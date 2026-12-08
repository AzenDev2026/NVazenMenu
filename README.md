# NVazenMenu

> A Windows 11 style start menu for KDE Plasma 6, forked from [Fenestra Menu 11](https://github.com/naykkalak/fenestra-menu-11).

![Plasma 6](https://img.shields.io/badge/Plasma-6.0%2B-blue)

NVazenMenu keeps the original plugin ID (`org.fenestra.menu11`), so existing configurations, pinned favorites and settings are preserved when upgrading from Fenestra Menu 11.

## Features

### Windows 11 style launcher

- Start menu with search, pinned apps, categories and power buttons
- Quick actions bar (screenshot, lock screen, terminal, files, calculator, settings)
- Recent apps and recommended documents
- Plugin sections and web search results

### Side panel: phone (KDE Connect) and system information

The button on the right of the search field opens a side panel with three sections,
switched with the **Phone** / **System** / **Both** buttons in the panel footer. The
last section used is remembered in the widget settings.

**Both (merged)** — system information at the top, phone actions below, in one
continuous column. The column scrolls when the menu is not tall enough for both, so
the phone controls stay reachable at any menu size. Notifications, SMS and "send a
link" work in this view too.

**Phone (KDE Connect)** — the Fenestra Menu 11 phone panel:

- Detection of paired devices, device name, connection state, battery and mobile network
- Music control (title, artist, play/pause, next/previous, volume, seek)
- Recent notifications, with reply and dismiss
- SMS, send a link or text, send files, browse the phone's files
- Clipboard, ring the phone, ping, take a photo, open KDE Connect

Data goes through D-Bus (`qdbus6` / `qdbus-qt6` / `qdbus`) and `kdeconnect-cli`;
nothing is hardcoded. KDE Connect must be installed and the phone paired.

**System** — live system information, refreshed every 5 seconds:

- Distribution, hostname and user
- Kernel version, KDE Plasma version, session type (Wayland/X11)
- CPU, memory, GPU, disk usage (root partition)
- Architecture and uptime

The data is collected by `contents/ui/code/system-info.sh` — nothing is hardcoded.

A "···" menu in the panel footer offers quick access to KDE Connect and KDE System
Info (KInfoCenter).

### Resizable menu

The menu size can be changed without losing the layout proportions:

- Widget settings → **Menu size** (60 % – 160 %): wider menus get more columns and
  more height, icons keep their size.
- While the menu is open: <kbd>Ctrl</kbd> + <kbd>=</kbd> / <kbd>Ctrl</kbd> + <kbd>−</kbd>
  to resize, <kbd>Ctrl</kbd> + <kbd>0</kbd> to reset to 100 %.

100 % keeps the original size for the current screen.

### Clean Recommended section

On the home page, recommended documents show only their names. Dates and folder paths remain available on the "Show all" page.

## Changes from Fenestra Menu 11

| Area | Fenestra Menu 11 | NVazenMenu |
| --- | --- | --- |
| Search field side button | KDE Connect phone panel | Side panel with Phone (KDE Connect) + System sections, or both merged |
| System information | — (external KInfoCenter) | Live section inside the side panel |
| Category tiles | Bright translucent cards | Tinted from the menu background (subtle border, theme-aware) |
| Menu size | 6 / 7 / 8 columns preset | Free 60 % – 160 % size (settings, Ctrl +/−) |
| Recommended documents | Name + "date · folder" subtitle | Name only (details on "Show all" page) |
| Display name | Fenestra Menu 11 | NVazenMenu |

## Installation

The folder must be named `org.fenestra.menu11` (the plugin ID is unchanged):

```bash
git clone https://github.com/AzenDev2026/NVazenMenu.git ~/.local/share/plasma/plasmoids/org.fenestra.menu11
systemctl --user restart plasma-plasmashell.service
```

Then right-click the panel → Enter Edit Mode → Add Widgets → search for **NVazenMenu**.

### Store updates can replace NVazenMenu

NVazenMenu deliberately keeps the upstream plugin ID `org.fenestra.menu11`.
Because of that, an update for **Fenestra Menu 11** from Discover / KDE Store
installs the upstream widget over these files (the display name changes back to
"Fenestra Menu 11"). Skip that update, or detach the store association first:

- open Discover → Fenestra Menu 11 and remove its store association, or
- delete its `<stuff>` entry from
  `~/.local/share/knewstuff3/plasmoids.knsregistry`, then reinstall NVazenMenu.

Reinstalling with `kpackagetool6 -t Plasma/Applet -u ~/.local/share/plasma/plasmoids/org.fenestra.menu11`
(or `git pull` in that directory) brings NVazenMenu back.

## Development

- QML changes take effect after restarting Plasma: `systemctl --user restart plasma-plasmashell.service`
- Watch runtime errors: `journalctl --user -u plasma-plasmashell.service -f`
- Syntax check (qmllint is not always in PATH): `/usr/lib/qt6/bin/qmllint <file>.qml`

## License

GPL-3.0-or-later. Based on [Fenestra Menu 11](https://github.com/naykkalak/fenestra-menu-11) (GPL-3.0+), itself based on Menu 11 Next by Eisteed and Menu 11 by adhe (GPL-2.0-or-later).
