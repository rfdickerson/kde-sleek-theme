#!/usr/bin/env python3
"""Install or undo the optional Takt profile for Dolphin in the current user account."""
import argparse
import hashlib
import json
import tempfile
import os
from pathlib import Path
import shutil
import subprocess
from xml.etree import ElementTree as ET

HERE = Path(__file__).resolve().parent
DATA = Path(os.environ.get('XDG_DATA_HOME') or Path.home() / '.local/share')
CONFIG = Path(os.environ.get('XDG_CONFIG_HOME') or Path.home() / '.config')
STATE = Path(os.environ.get('XDG_STATE_HOME') or Path.home() / '.local/state') / 'takt-dolphin'
LAUNCHER = DATA / 'applications/org.kde.dolphin.desktop'
TOOLBAR = DATA / 'kxmlgui5/dolphin/dolphinui.rc'
STYLE = DATA / 'takt/dolphin.qss'
WRAPPER = STYLE.with_name('takt-dolphin')
PLUGIN = STYLE.parent / 'qt6/styles/takt.so'
MANIFEST = STATE / 'files.json'
APPLIED = STATE / 'applied.json'
V6_QSS = 'e6399d87ae6e2b68b52a724e7e4b54297042d257bc63aa26c9a92e0fa1d81427'
SETTINGS = {
    'General': {'ShowStatusBar': 'FullWidth', 'ShowZoomSlider': 'true'},
    'Icons': {'Theme': 'Takt'},
    'MainWindow/Toolbar mainToolBar': {'IconSize': '16'},
    'DetailsMode': {'PreviewSize': '22', 'LeftPadding': '8', 'RightPadding': '8'},
    'IconsMode': {'PreviewSize': '48', 'IconSize': '48', 'TextWidthIndex': '1'},
    'PlacesPanel': {'IconSize': '16'},
    'KFileDialog Settings': {'Places Icons Auto-resize': 'false', 'Places Icons Static Size': '16'},
}
PREVIOUS = {
    'IconsMode': {'PreviewSize': '64'},
    'KFileDialog Settings': {'Places Icons Static Size': '22'},
}


def profile_settings():
    settings = SETTINGS.copy()
    # Mirror KIO's default thumbnail plugins except folder collages. Never
    # replace an explicit plugin list or turn on text file previews.
    plugins = subprocess.check_output(['qtpaths6', '--plugin-dir'], text=True).strip()
    available = {path.stem for path in (Path(plugins) / 'kf6/thumbcreator').glob('*.so')}
    files = available - {'directorythumbnail', 'textthumbnail'}
    if 'directorythumbnail' in available and files:
        settings['PreviewSettings'] = {'Plugins': ','.join(sorted(files))}
    return settings


def applied_settings(old):
    if APPLIED.exists():
        return json.loads(APPLIED.read_text())
    # Older profiles only saved the original values.
    return {group: {key: PREVIOUS.get(group, {}).get(key, SETTINGS[group][key])
                    for key in keys} for group, keys in old.items()}


def config_args(group, key):
    groups = [arg for name in group.split('/') for arg in ('--group', name)]
    return ['--file', 'dolphinrc', *groups, '--key', key]


def setting(group, key):
    return subprocess.check_output(['kreadconfig6', *config_args(group, key)], text=True).rstrip('\n')


def write_setting(group, key, value):
    subprocess.run(['kwriteconfig6', *config_args(group, key),
                    value or '--delete'], check=True)


def toolbar_actions(path):
    bar = ET.parse(path).find('./ToolBar[@name="mainToolBar"]')
    return [item.get('name') for item in bar] if bar is not None else []


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def verify_files():
    if MANIFEST.is_file():
        expected = json.loads(MANIFEST.read_text())
    else:
        # Original profile: no plugin or helper installed.
        expected = {STYLE.name: V6_QSS, LAUNCHER.name: digest(STATE / 'launcher')}
    for path in (LAUNCHER, STYLE, PLUGIN, WRAPPER):
        if path.is_symlink() or (path.exists() and digest(path) != expected.get(path.name)):
            raise SystemExit(f'Customized file left intact at {path}.')
    return expected


def install(upgrade):
    if not (DATA / 'icons/Takt/index.theme').is_file():
        raise SystemExit('Install the Takt packages first with bash install.sh.')
    settings = STATE / 'settings.json'
    if settings.exists() != upgrade:
        raise SystemExit('Use --upgrade for an existing Dolphin profile, or no arguments for a fresh install.')
    if upgrade:
        verify_files()
        old = json.loads(settings.read_text())
    else:
        old = {}
        for path in (LAUNCHER, STYLE, TOOLBAR, PLUGIN, WRAPPER):
            if path.exists() or path.is_symlink():
                raise SystemExit(f'Existing customization at {path} was left intact.')

    launcher = Path('/usr/share/applications/org.kde.dolphin.desktop').read_text()
    original = 'Exec=dolphin %u\n'
    if original not in launcher or any(c in str(WRAPPER) for c in '"\\`$%:\n'):
        raise SystemExit('Unsupported Dolphin launcher or plugin path.')
    launcher = launcher.replace(original, f'Exec="{WRAPPER}" %u\n', 1)
    changes = []
    applied = applied_settings(old)
    for group, keys in profile_settings().items():
        prior = old.setdefault(group, {})
        managed = applied.setdefault(group, {})
        for key, value in keys.items():
            current = setting(group, key)
            if key not in prior:
                if current and (upgrade or group == 'PreviewSettings'):
                    continue
                prior[key] = current
            elif current != managed.get(key):
                # Preserve changes made in Dolphin after installing the profile.
                continue
            managed[key] = value
            if current != value:
                changes.append((group, key, value))

    with tempfile.TemporaryDirectory() as temp:
        subprocess.run(['bash', HERE.parent / 'style/build.sh', temp], check=True)
        STATE.mkdir(mode=0o700, parents=True, exist_ok=True)
        (STATE / 'launcher').write_text(launcher)
        files = {STYLE: HERE / 'takt.qss', WRAPPER: HERE / 'takt-dolphin',
                 PLUGIN: Path(temp) / 'styles/takt.so', LAUNCHER: STATE / 'launcher'}
        if not upgrade:
            TOOLBAR.parent.mkdir(exist_ok=True, parents=True)
            shutil.copyfile(HERE / 'dolphinui.rc', TOOLBAR)
        settings.write_text(json.dumps(old, indent=2))
        APPLIED.write_text(json.dumps(applied, indent=2))
        for target, source in files.items():
            target.parent.mkdir(exist_ok=True, parents=True)
            # Replace by rename so an existing window can finish using its old plugin.
            with tempfile.NamedTemporaryFile(dir=target.parent, delete=False) as stream:
                stream.write(source.read_bytes())
            staged = Path(stream.name)
            staged.chmod(0o755 if target in (PLUGIN, WRAPPER) else 0o644)
            staged.replace(target)
        MANIFEST.write_text(json.dumps({path.name: digest(path) for path in files}, indent=2))
    for group, key, value in changes:
        write_setting(group, key, value)
    print(f'Dolphin profile installed. Original preferences saved in {STATE}.')


def restore():
    old = json.loads((STATE / 'settings.json').read_text())
    applied = applied_settings(old)
    expected = verify_files()
    for group, keys in old.items():
        for key, original in keys.items():
            if setting(group, key) == applied[group][key]:
                write_setting(group, key, original)
    if TOOLBAR.is_file() and toolbar_actions(TOOLBAR) == toolbar_actions(HERE / 'dolphinui.rc'):
        shutil.move(TOOLBAR, STATE / 'dolphinui.rc.bak')
    for path in (LAUNCHER, STYLE, WRAPPER, PLUGIN):
        if path.name in expected:
            path.unlink(missing_ok=True)
    MANIFEST.unlink(missing_ok=True)
    APPLIED.unlink(missing_ok=True)
    (STATE / 'settings.json').rename(STATE / 'settings.json.bak')
    print('Dolphin preferences restored.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument('--restore', action='store_true')
    mode.add_argument('--upgrade', action='store_true')
    args = parser.parse_args()
    restore() if args.restore else install(args.upgrade)
