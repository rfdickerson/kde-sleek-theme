# Takt contrast audit

Generated with `python3 tools/contrast.py`. Ratios use linearized sRGB and unrounded values for decisions. **Bold** means below the target. File palettes are compared before application overrides. Current uses the saved KDE settings.

| Pair | Target | Breeze Light | Current Takt | Takt | TaktBlue | TaktGraphite | TaktPlum | TaktRose |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Body text | 4.5 | 15.21 | 18.10 | 18.10 | 18.10 | 18.10 | 18.10 | 18.10 |
| Secondary text | 4.5 | **3.69** | 7.03 | 7.03 | 7.03 | 7.03 | 7.03 | 7.03 |
| Links | 4.5 | **4.30** | 6.41 | 7.57 | 9.22 | 15.33 | 10.18 | 9.37 |
| Error text | 4.5 | **4.26** | 5.00 | 5.00 | 5.00 | 5.00 | 5.00 | 5.00 |
| Warning text | 4.5 | **2.83** | 7.94 | 7.94 | 7.94 | 7.94 | 7.94 | 7.94 |
| Success text | 4.5 | **2.87** | 7.72 | 7.72 | 7.72 | 7.72 | 7.72 | 7.72 |
| Selected text | 4.5 | **2.49** | 7.91 | 5.13 | 6.76 | 11.55 | 7.90 | 6.58 |
| Focus on view | 3 | **2.49** | 3.79 | 5.13 | 6.76 | 11.55 | 7.90 | 6.58 |
| Focus on panel | 3 | **2.18** | 3.41 | 4.62 | 6.09 | 10.40 | 7.11 | 5.92 |
| Hover on view | 3 | **2.49** | 3.79 | 3.47 | 5.01 | 7.34 | 6.14 | 5.27 |

## Takt control surfaces

Calculated from the KDE highlight #ef75b8. The meter uses the light end of its gradient. Qt controls require the Takt widget style. Thresholds apply to the unrounded ratios.

| Corrected control | Before | Shade | Background | After |
|---|---:|---|---|---:|
| Qt focus ring against panel | 2.39 | #d367a2 | #f3f3f1 | 3.033 |
| Dashboard plot and Alt+Tab on white | 2.66 | #df6dac | #ffffff | 3.034 |
| Dashboard meter and Dolphin selection stripe | 1.97 | #be5d93 | #dededb | 3.009 |
| Qt progress bar | 1.75 | #b25789 | #d2d2cf | 3.002 |

Other controls, including static assets that use the unmodified highlight.

| Pair | Foreground | Background | Ratio | Target | Result |
|---|---|---|---:|---:|---|
| Plasma focus underline and Konsole tab rule | #ef75b8 | #ffffff | 2.66 | 3 | Below target |
| Plasma SVG meter against track | #ef75b8 | #dededb | 1.97 | 3 | Below target |
| Field border on white | #858582 | #ffffff | 3.70 | 3 | Pass |
| Scrollbar on panel | #858582 | #f3f3f1 | 3.33 | 3 | Pass |
| Inactive title text | #525252 | #f3f3f1 | 7.03 | 4.5 | Pass |
| Tooltip text | #161616 | #ffffff | 18.10 | 4.5 | Pass |

## Editor and terminal

- Takt minimum on default paper — Konsole ANSI 5.58:1, Kate syntax 6.78:1.
- TaktPlum minimum on default paper — Konsole ANSI 6.25:1, Kate syntax 6.49:1.
