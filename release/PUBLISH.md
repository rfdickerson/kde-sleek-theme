# Publishing Takt 1.7.0 Beta 2

The GitHub bundle is self-contained apart from system dependencies. The KDE Store distributes independent components. Keep the full zip off the Store. Plasma package managers cannot run its installer. Use one installation method per component.

## Build and verify

From the repository root, run the following on a KDE Plasma 6 development system with Python 3, Qt 6 Widgets development tools, KDE QML modules, kpackagetool6, a C++17 compiler, pkg-config and unzip.

```bash
python3 tools/release.py
QMLTESTRUNNER="$(qtpaths6 --query QT_INSTALL_BINS)/qmltestrunner" bash tools/check-release.sh
```

Point QMLTESTRUNNER to the distribution's Qt 6 test runner if it lives elsewhere. The checks use temporary home and data directories. The numeric package version 1.6.91 is higher than the previous dashboard 1.6.5 and lower than stable 1.7.0. Keep the prerelease tag separate from the numeric KDE version.

## GitHub

Use [the release notes](NOTES.md) as the body. Review the source commit and ensure the matching revision is available on the remote before creating a draft. From a clean release checkout, the following creates a remote tag and draft prerelease when run by the publisher.

```bash
gh release create v1.7.0-beta.2 --draft --prerelease --target "$(git rev-parse HEAD)" \
  --title "Takt 1.7.0 Beta 2 for Plasma 6" --notes-file release/NOTES.md \
  dist/1.7.0-beta.2/initial/github/{Takt-Plasma6-1.7.0-beta.2.zip,SHA256SUMS}
```

Review the draft, download both assets and verify the checksum before publishing. The repository's Takt-Plasma6.zip is an identical convenience copy. Do not attach the internal test package or upload a second copy. [GitHub release documentation](https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository)

## KDE Store

1. Use [the listing copy and screenshot links](STORE.md). The upload categories follow Fedora's Plasma 6.8.4 files under /usr/share/knsrcfiles. Confirm the corresponding labels in the live Store. The Plasma Style provider on this system still filters for the version 5 SVG format. Keep X-Plasma-API at 5.0 and check that the style actually appears in Get New Plasma Styles.
2. Publish the red color scheme, icons and Plasma style separately. Record their numeric product IDs. Check each via Get New in a fresh account. The new desktop layout also requires the Takt Panel widget and switcher. Dashboard and wallpapers are independent.
3. Save those five IDs as positive JSON integers in a file outside the repository with keys `colorschemes`, `icons` `plasma-themes`, `plasmoids` (Takt Panel, not Dashboard) and `kwinswitcher`. Use product IDs, not download file IDs. Run `python3 tools/release.py --store-ids /path/to/store-ids.json`. This adds KNewStuff dependencies to the Store edition only. Check the resulting metadata with `unzip -p dist/1.7.0-beta.2/linked/store/Takt-Global.zip metadata.json`.
4. Upload the linked Global Theme last. Never upload `initial/hold/Takt-Global.zip`. It only tests the package structure. Verify actual dependency downloads and application on a clean Plasma account before announcing one-click installation. The offline tests cannot exercise the Store service.
5. Keep the QML decoration in the GitHub package. This host's window-decorations.knsrc extracts Aurorae archives into aurorae/themes, while the Takt QML decoration uses kwin/decorations. The optional Dolphin plugin, SDDM theme, Kate and Konsole files also stay in the GitHub bundle.

For each public download, verify the license, screenshot, release number and source link. Keep the Carbon notices with the icons and widget. Check the [KDE component overview](https://develop.kde.org/docs/plasma/) and current upload terms. Test uninstall after switching back to Breeze.
