# Takt for KDE Plasma 6

**1.7.0 Beta 2** · [Release notes](release/NOTES.md) · [Installation](#use-it) · [Credits](NOTICE.md) · [Report a bug](https://github.com/rfdickerson/kde-sleek-theme/issues)

Takt is a light, Swiss-inspired theme for Plasma 6. It pairs IBM Plex typography with [IBM Carbon](https://www.carbondesignsystem.com/) icons, a coordinated set of desktop styles and an optional six-part dashboard.

![Dashboard rendered in Qt with sample data](preview.png)

## Design philosophy

In German, *Takt* can mean both rhythm and tact. A familiar rhythm tells you where to look. Tact is knowing how little of your attention a desktop should ask for.

Takt borrows the grid and typographic hierarchy of Swiss graphic design to support two ways of reading. Glance down the right edge of the system monitor and you can compare CPU, memory and GPU usage. Follow one row across and you can see how that reading changed over the last minute. Bold figures, fine rules and generous margins make room for both kinds of attention.

Paper-white surfaces give small touches of color their character. A green battery gauge and a violet playback bar give two similar shapes distinct identities. Your KDE accent marks the active window, the selected date and the controls that have focus. Each has a distinct shape or position so the layout still reads clearly in graphite.

The same restraint guides motion. When the calendar slides to another month, the weekday headings stay put. When a chart scrolls, its scale holds steady. Keeping those reference points in place lets you follow what changed and get back to your work.

## Use it

Download the [complete Plasma 6 bundle](https://github.com/rfdickerson/kde-sleek-theme/raw/main/Takt-Plasma6.zip) or use this checkout. Install IBM Plex Sans, Mono and Serif for the intended typography. The optional Dolphin profile and login screen have separate installation steps.

1. From the unpacked folder, run `bash install.sh` as your usual desktop user. The installer copies the theme packages into your XDG data directory, normally `~/.local/share`.
2. In **System Settings → Colors & Themes → Global Theme**, choose **Takt**. Select **Desktop layout** for the top panel and slate grey desktop. This replaces your existing panels and widgets. Choose appearance only to keep their placement.

   ![Takt desktop layout with representative windows](share/plasma/look-and-feel/org.takt.desktop/contents/previews/preview.png)

3. Optional — Right-click the desktop, open **Add Widgets**, and drag **Takt Dashboard** onto your desktop. The widget also works with other Plasma styles.
4. The dashboard requests 1248 × 952 logical pixels for the illustrated layout. If an existing widget looks small, resize it to that size. Plasma applies the display scale automatically. The 24-pixel gaps scale with the dashboard. Narrow and portrait widgets switch to one column. Short views scroll vertically so labels stay readable. For separate cards, add several copies and choose one card in each widget’s settings.

**Takt uses light application surfaces.** The top panel follows the active title bar gradient, with white text and icons. Choose your accent in **System Settings → Colors & Themes → Colors**. Progress bars, sliders, switches, selections and dashboard graphs follow that color. The default is Swiss red (`#D52418`). If you prefer the previous blue, choose `#0F62FE`.

Takt uses new package IDs. If you used the theme under its previous name, the old packages and widget settings stay in place. Select Takt and add Takt Dashboard separately.

The global theme selects the Plasma style, color scheme, Takt icons, fonts and KWin decoration. Breeze supplies icons outside the Carbon set. Use **Plasma Style** alone to keep your current fonts and window borders. The default desktop is clear. The 38-pixel panel includes a launcher, workspace switcher, grouped tasks for the current desktop, system tray and clock. Takt Panel supplies the shadowed accent treatment and semibold captions. It uses Plasma 6.8 panel internals and replaces some app-provided icons, which may hide details in the original artwork.

## KRunner

Select **Takt** under Plasma Style and Icons, then press **Alt+Space**. A thin accent line marks the focused field. The current result has a tinted background and a solid accent bar. The help, pin, configure, search and clear actions use Carbon icons. These changes also apply to other Plasma controls using the same theme assets. KRunner keeps its standard layout, search providers and shortcuts.

![Plasma search field and Milou result rows with sample data](specimens/krunner.png)

## Automatic contrast

The Takt Qt widget style, dashboard and Alt+Tab switcher darken bright indicators on light surfaces to reach 3:1. The style changes selected text to black or white when its contrast is below 4.5:1. The calendar chooses a contrasting date label. Your KDE accent and desktop color settings remain unchanged. Static Plasma SVG controls and the Konsole tab stylesheet still use KDE’s highlight directly.

[Review the contrast measurements](specimens/contrast.md) or run `python3 tools/contrast.py` from the project root to compare your current KDE palette with Breeze Light and Takt.

## Alt+Tab window switcher

After installation, open **System Settings → Window Management → Task Switcher**. Choose **Takt** for the main visualization and apply. Hold Alt and press Tab or Shift+Tab to cycle, use the arrow keys to move around the grid, or click a window. The numbers show the current order. KWin controls ordering, filtering and shortcuts.

![Takt in KDE’s Task Switcher preview](specimens/switcher.png)

Switch back to **Thumbnail Grid** or another layout before uninstalling Takt.

## Desktop wallpaper

The layout uses Plasma’s solid color plugin with Slate Grey (`#708090`). The complete bundle also includes **Takt — Slate** for the wallpaper picker. Choose **Takt — Folio** in Desktop and Wallpaper settings for layered paper and a vermilion disc. The installer keeps your current wallpaper.

## Login and lock screens

![Takt SDDM preview with sample data](share/sddm/themes/takt/preview.png)

The user installer adds **Takt — Signal** to the wallpaper collection. It leaves your current backgrounds and login manager unchanged. Select Signal under **System Settings → Screen Locking → Appearance**. Keep the clock enabled. Plasma draws the clock, unlock prompt and media controls.

On **Plasma Login Manager**, open **Login Screen** in System Settings and select the same image as the background. If it is missing from the picker, browse to [Signal landscape](share/wallpapers/Takt/contents/images/3840x2160.png) or [Signal portrait](share/wallpapers/Takt/contents/images/2160x3840.png). Apply the change with administrator permission. The native login screen retains its own controls.

On **SDDM with Qt 6**, preview the separate theme from the unpacked folder with `sddm-greeter-qt6 --test-mode --theme "$PWD/share/sddm/themes/takt"`. Test mode may omit sessions and power actions. To install on an SDDM system, copy the theme to a new system directory and select **Takt** in the SDDM settings panel.

```sh
sudo mkdir /usr/share/sddm/themes/takt &&
    sudo install -m 0644 share/sddm/themes/takt/* /usr/share/sddm/themes/takt/
```

Switch back to another login theme before removing that system directory. Choose a different lock wallpaper before uninstalling Takt. The user installer only manages the user wallpaper package. Run `python3 tools/signal.py` with Pillow to regenerate the artwork.

## Recommended KDE settings

Install **IBM Plex Sans** and **IBM Plex Mono** before applying the global theme. On Fedora, install `ibm-plex-sans-fonts` and `ibm-plex-mono-fonts`. For the dashboard, add `ibm-plex-serif-fonts`. The Sans package includes Condensed. The fonts are available from [IBM Plex](https://github.com/IBM/plex).

| KDE setting | Recommended setup |
| --- | --- |
| **Fonts** | Use **IBM Plex Sans Regular 10 pt** for general text and menus, **Medium 10 pt** for toolbars, **Semibold 10 pt** for window titles and **Regular 9 pt** for the smallest readable font. Use **IBM Plex Mono 10 pt** for fixed-width text. These are the global theme defaults. Both optional Takt profiles use **IBM Plex Mono 11 pt** in Konsole. |
| **Colors & Themes** | Apply the **Takt** global theme to get the matching Plasma style, light color scheme, icon theme and window decoration together. For the combination shown in the pink preview, set a custom accent of **`#E22686`**. The theme’s default accent is Swiss red **`#D52418`**. |
| **Window Decorations** | For the sparse layout shown in the theme, keep the window menu button on the left and minimize, maximize and close on the right. |
| **Display Configuration** | Use the monitor’s native resolution and choose a scale that makes desktop text comfortable. The dashboard was tested at **100%, 145% and 200%**. At 145%, start with a dashboard size of about **1248 × 952 logical pixels** and adjust it to fit your desktop. |
| **Wallpaper** | Use **Slate Grey** (`#708090`) for the default layout. |
| **Animation speed** | Start with Plasma’s default speed. Choose **Instant** if you prefer a still dashboard with live readings. |

## Included color schemes

The installer adds five light schemes under **System Settings → Colors & Themes → Colors**. They share Takt’s paper-white surfaces. To use a scheme’s own highlight, set **Accent color** to **From current color scheme**.

| Scheme | Accent |
| --- | --- |
| **Takt** | Swiss red `#D52418` |
| **Takt Plum** | Deep plum `#70435F`, matching the folder icons and Konsole profile |
| **Takt Rose** | Magenta rose `#AF1D66` |
| **Takt Blue** | Cobalt blue `#1856BD` |
| **Takt Graphite** | Neutral charcoal `#393939` |

## Windows and type

![Active and inactive Takt windows in KDE’s decoration preview](windows.png)

The Takt window decoration uses KWin’s Aurorae QML engine. It follows your configured title bar button order and border size. Active windows have an edge-to-edge title bar tinted with the KDE accent, a subtle vertical gradient and white text. Bright accents are darkened for readable controls, and the stripe retains the original highlight color. The Normal border setting gives restored windows 9 logical pixels on the sides and bottom. The outer edge runs continuously past the title bar stripe, and the drop shadow sits outside the frame. Maximized windows suppress the shadow. Inactive windows use light gray with muted text. The flat window controls span the title bar height. Hovering over Close turns its background red. Dolphin’s folder icon switches from pale pink to plum when the window loses focus.

Select **Takt** under **Colors** for light application toolbars. Applications that draw their own title bars or use their own palettes may keep their own styling.

- **Chrome** can use Takt’s outer frame. In Chrome’s **Appearance** settings, enable **Use system title bar and borders** and check a restored window. Chrome still draws its tabs and toolbar.
- **Electron apps** can pick up Takt when KWin draws the outer frame. If the app draws controls inside its own window, adding a KWin frame can leave both sets of controls visible.

## Dolphin

The optional Dolphin profile uses IBM Plex Sans, with 14px file and navigation labels and 12px status text at the default scale. The 48px toolbar has a white path field with a thin gray border. Large folder icons use a plum gradient with white pictograms. Places uses 16px monochrome icons and a 4px active location stripe. KDE handles row sizing, group headings, navigation and eject buttons. A neutral fill marks selected files and a square 2px outline marks keyboard focus.

[Icon view](specimens/dolphin-icons.png), [Details view](specimens/dolphin-details.png) and [pink at 145% scale](specimens/dolphin-pink.png) show Dolphin in a test session. The default icon view uses 48px folders at a 96px vertical interval for single-line names. Saved zoom, font size, compact spacing, label wrapping and window width can change the grid. Dolphin controls the final status bar height, column widths and drive warnings. The Places panel remains resizable.

The profile omits folder collages from the default thumbnail plugins and keeps file previews. An explicit plugin list takes precedence. To change this later, open Dolphin's preview settings and toggle the Folders entry.

After installing the theme, run `python3 dolphin/apply.py` for a new profile or `python3 dolphin/apply.py --upgrade` for an existing Takt profile. The profile builds a user-local Qt 6 style plugin. It needs a C++17 compiler, pkg-config, Qt 6 Widgets development files, qtpaths6 and moc. Open Dolphin from the application launcher or run `~/.local/share/takt/takt-dolphin --new-window`. An existing window can keep its previous style until reopened.

The launcher scopes the native style and stylesheet to Dolphin. Plain `dolphin` uses the desktop application style. Other Qt 6 Widgets applications can opt in individually. For example, run `QT_PLUGIN_PATH="$HOME/.local/share/takt/qt6${QT_PLUGIN_PATH:+:$QT_PLUGIN_PATH}" kdialog -style Takt --msgbox "Takt"`. The Qt style uses square dialog buttons and tooltips, accent-colored menu markers, aligned checkboxes and radio buttons, and scrollbars that widen on hover. Plasma has its own matching scrollbar. The Qt details apply only to applications running the Takt widget style. To update an existing Takt Dolphin profile after installing the theme, run `python3 dolphin/apply.py --upgrade` and reopen Dolphin from the launcher.

The profile preserves existing custom launchers and toolbars by stopping if it finds one. To undo this profile before removing Takt, run `python3 dolphin/apply.py --restore`. This restores the saved Dolphin preferences if they still match the profile and leaves your KDE color and button choices alone.

The dashboard uses 21px section headings and 13px labels. The clock, temperature and percentages use bold Plex Sans. Plex Mono aligns chart labels, sensor details and media times. IBM Plex Sans Condensed keeps calendar and power controls compact. The media card pairs a bold IBM Plex Serif track title with an italic album name.

![Plasma controls rendered with the Takt style](controls.png)

## Try the Takt application style

Use **Breeze** under **System Settings → Colors & Themes → Application Style** for everyday use. To try Takt’s Qt Widgets style in a separate Kate or Konsole process, run one of these commands from the unpacked folder.

```sh
bash style/preview-app.sh kate
bash style/preview-app.sh konsole
```

The launcher builds the plugin in a temporary directory and uses it for that process. It requires the same Qt 6 build tools as the optional Dolphin profile. Takt styles the application chrome, including menus, toolbars and tabs. Kate’s editor colors and Konsole’s terminal palette come from their own settings. Choose the same theme in both apps using the instructions below.

## Motion

[Watch an eight-second dashboard preview](specimens/dashboard-motion.mp4) with sample readings and a pink accent.

The dashboard uses white cards with candy-colored section markers, short gradient rules, and battery and media fills. Charts follow the KDE accent.

The clock crossfades at each minute and the calendar slides between months. System charts scroll between samples. The current weather icon moves while the forecast stays still. Cover art fades in once loaded, and playback progress moves between player updates. Charge levels ease into place. The signal indicator responds to strength changes and transfer arrows move when active rates change.

Transitions follow Plasma’s animation speed. Choose **Instant** to disable motion while keeping live readings. Continuous animations pause when their cards scroll out of view.

## Konsole and Kate

Run `bash install.sh` and reopen the applications. Choose a matching pair independently of your Plasma accent.

| Theme | Paper | Cursor and keywords | Use |
|---|---|---|---|
| **Takt** | White | Swiss red cursor and deep red keywords | Matches the default desktop |
| **Takt Plum** | Warm white | Plum | Matches the plum desktop and folder icons |

- **Konsole** — Open **Settings → Switch Profile** and select **Takt** or **Takt Plum**. Both profiles use IBM Plex Mono 11 pt. To keep your current shell and shortcuts, edit your existing profile and choose the matching color scheme under **Appearance** instead.
- **Konsole tabs** — Under **Settings → Configure Konsole → Tab Bar**, enable the custom stylesheet and select `~/.local/share/konsole/TaktTabs.qss` (or the equivalent under `$XDG_DATA_HOME`). The active tab follows the KDE accent. This setting applies across profiles. Disable the custom stylesheet before removing Takt.
- **Kate** — Open **Settings → Configure Kate → Color Themes** and select **Takt** or **Takt Plum** as the default editor theme. For matching type, choose **IBM Plex Mono 11 pt** under **Fonts & Colors** or the font settings for your Kate version.

Functions use terminal blue, strings use green, types use teal and numbers use ochre. Kate marks searches in gold and replacements in mint. Run `python3 tools/editor_themes.py` to rebuild the Takt terminal palette and both Kate themes. The existing Takt Plum terminal palette is an input.

## Card behavior

- **Clock** uses local time. Click a date to see its agenda, use the arrows to move between months, and click the month name to return to today. With the calendar focused, use the arrow keys to move by day or week and Home to return to today. In settings, enter local events one per line, for example `2027-01-28 11:00-11:30 Standup`. The widget stores entries in its configuration. It does not sync external calendars.
- **System monitor** samples KDE System Monitor every two seconds for CPU, memory and GPU plots. The three charts share a 0–100% scale and show the last 60 seconds. Hover over a reading for its time and value. Gaps indicate missing samples. Available sensors depend on your hardware and drivers.
- **Weather** stays offline until you enter a city or postal code. The card sends the query to [Open-Meteo geocoding](https://open-meteo.com/en/docs/geocoding-api) and uses the first result’s coordinates for the [forecast](https://open-meteo.com/en/docs). It refreshes every 30 minutes while loaded. Clear the field to disable it. Weather data by [Open-Meteo](https://open-meteo.com/), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Temperatures are rounded to whole degrees Celsius.
- **Media** uses Plasma’s MPRIS player. Available actions depend on the current player. Click the progress bar to seek if supported. When no cover is available, the widget draws a geometric print in black and the current accent color.
- **Power** shows the internal battery, remaining time where available and the active power profile. When discharging, the widget shows a low battery warning at 20% and a critical warning at 5%. The live graph records up to one hour of charge percentage while loaded. The preview shows an example charge history.
- **Network** shows NetworkManager connection state, Wi-Fi strength, aggregate transfer rates and VPN and Ethernet indicators. The live signal value is a percentage.

The screenshot uses example data from `tools/Preview.qml`. No example accounts, locations, appointments or media are loaded by the installed widget.

## Compatibility and removal

Tested on Fedora with Plasma 6.8.4 and Qt 6.12.1. The dashboard uses KDE System Monitor, Plasma NetworkManager, and private Plasma battery, power-profile and MPRIS QML modules. Distribution packaging and private interfaces can vary across Plasma versions. The Plasma style works independently.

To remove, switch to another theme, remove Takt Panel and any dashboard widgets and run `bash install.sh --remove` from the same folder. Removing packages does not restore a previous panel layout. The installer checks for changed files before copying or removing anything. Widget preferences are managed by Plasma.

## Carbon assets

Takt includes Carbon tray icons for volume, mute, Bluetooth, notifications and Do Not Disturb.

![Tray icon states at 145% scale](specimens/takt-tray.png)

The adapted icons come from [@carbon/icons 11.93.0](https://registry.npmjs.org/@carbon/icons/-/icons-11.93.0.tgz) under the Apache 2.0 license. The icon theme and dashboard each include the license and attribution. Run `python3 tools/carbon.py /path/to/icons-11.93.0.tgz` to regenerate the palette-aware SVGs. The script checks the pinned SHA-512 digest before parsing the archive. Installation uses the included assets offline.

[Compare blue, orange, pink and dark gray accents](specimens/takt-accents.png) or [view the dashboard at 145% with KDE’s pink highlight](specimens/dashboard-pink-145.png).

## Support Takt

If you enjoy using Takt, you can [buy me a coffee](https://buymeacoffee.com/rfdickerson).

## Development

The slate desktop layout is a local update after Beta 1. Build with `python3 tools/release.py --local` and run `bash tools/check-release.sh desktop` with Node.js available. The published Beta 1 predates this layout.

The generated SVGs and color files are included. Run `python3 tools/generate.py` for Plasma and `python3 tools/folders.py` for the folder icons. With Qt 6 development tools and Plasma installed, run these commands from the project root. Use your distribution’s Qt 6 tool paths if needed.

```sh
export QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software QT_QPA_PLATFORMTHEME=kde
export XDG_DATA_HOME="$PWD/share"
export XDG_CONFIG_HOME="$(mktemp -d)"
printf '[Theme]\nname=takt\n' > "$XDG_CONFIG_HOME/plasmarc"
sed 's/213,36,24/226,38,134/g' share/color-schemes/Takt.colors > "$XDG_CONFIG_HOME/kdeglobals"
qmltestrunner -input tools
bash style/build.sh "$XDG_CONFIG_HOME/qt6"
"$(qtpaths6 --query QT_INSTALL_LIBEXECS)/moc" $(pkg-config --cflags Qt6Widgets) tools/tst_style.cpp -o "$XDG_CONFIG_HOME/tst_style.moc"
c++ -std=c++17 -I"$XDG_CONFIG_HOME" tools/tst_style.cpp $(pkg-config --cflags --libs Qt6Widgets) -o "$XDG_CONFIG_HOME/teststyle"
QT_PLUGIN_PATH="$XDG_CONFIG_HOME/qt6" "$XDG_CONFIG_HOME/teststyle"
# Verify that a dark application palette cannot switch the widgets to dark mode.
cp /usr/share/color-schemes/BreezeDark.colors "$XDG_CONFIG_HOME/kdeglobals"
qmltestrunner -input tools
cp share/color-schemes/Takt.colors "$XDG_CONFIG_HOME/kdeglobals"
plasmawindowed --smoke-test org.takt.dashboard
c++ -std=c++17 tools/render.cpp $(pkg-config --cflags --libs Qt6Quick Qt6Widgets) -o "$XDG_CONFIG_HOME/render"
"$XDG_CONFIG_HOME/render" tools/Preview.qml preview.png
"$XDG_CONFIG_HOME/render" tools/Controls.qml controls.png
"$XDG_CONFIG_HOME/render" tools/Windows.qml windows.png
```

Use `tools/Live.qml` in place of `tools/Preview.qml` for a private local test. Live renders can include your network name and current media.
