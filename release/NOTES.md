# Takt 1.7.0 Beta 2 for KDE Plasma 6

A paper-white desktop with IBM Plex type, Carbon icons and a Swiss red accent. Pick another accent in System Settings to carry it through the dashboard, window borders and task switcher.

## Try it

Download **Takt-Plasma6-1.7.0-beta.2.zip** and **SHA256SUMS** from this release. In the download directory, verify and install for your user.

```bash
sha256sum --check SHA256SUMS
unzip Takt-Plasma6-1.7.0-beta.2.zip
cd Takt
bash install.sh
```

Install IBM Plex Sans, Mono and Serif from your distribution. Choose Takt under **Global Theme** and apply appearance settings. Choose Desktop layout for the slate grey wallpaper and compact top panel. This replaces existing panels and widgets. Appearance only keeps their placement. Add **Takt Dashboard** from Add Widgets. To undo, switch away from Takt, remove its widgets and run `bash install.sh --remove` from the same folder.

## Highlights

- New slate grey desktop with a single top panel, white Carbon icons, semibold task labels and an accent gradient. Includes a matching startup screen.

- Six dashboard cards with a compact single-column mode. Weather contacts Open-Meteo only after you enter a city.
- Numbered Alt+Tab thumbnails, five light palettes, matching Kate and Konsole colors, Signal and Folio wallpapers.
- Adaptive indicator contrast in the dashboard, task switcher and optional Qt style.
- Dolphin uses KDE’s native Places delegate again. This fixes a crash when clicking folders in the sidebar.

## Before upgrading

Changed KDE packages report **1.6.91** so upgrades to 1.7.0 sort correctly. If you already use the optional Dolphin profile, run `python3 dolphin/apply.py --upgrade` after installation and reopen Dolphin. The base installer doesn't build the style or change your login manager. See README.md for optional components and their removal instructions.

Tested locally on Fedora with Plasma 6.8.4 and Qt 6.12.1. This beta is light-only. Plasma SVG controls and Konsole tabs can have low contrast with bright accents. SDDM is a separate Qt 6 theme, tested in preview only. Report issues with your Plasma version, distribution, display scale and steps to reproduce at https://github.com/rfdickerson/kde-sleek-theme/issues.
