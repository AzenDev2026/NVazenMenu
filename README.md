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

### System information panel

The button on the right of the search field opens a side panel with live system information, refreshed every 5 seconds:

- Distribution, hostname and user
- Kernel version, KDE Plasma version, session type (Wayland/X11)
- CPU, memory, GPU, disk usage (root partition)
- Architecture and uptime

The data is collected by `contents/ui/code/system-info.sh` — nothing is hardcoded. A "···" menu in the panel footer offers quick access to KDE System Info (KInfoCenter).

### Clean Recommended section

On the home page, recommended documents show only their names. Dates and folder paths remain available on the "Show all" page.

## Changes from Fenestra Menu 11

| Area | Fenestra Menu 11 | NVazenMenu |
| --- | --- | --- |
| Search field side button | KDE Connect phone panel | System information panel |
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
