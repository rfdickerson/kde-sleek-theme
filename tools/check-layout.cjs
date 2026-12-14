// Exercise the packaged desktop script against Plasma's scripting interface.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const data = process.argv[2];
const base = data + '/plasma/look-and-feel/org.takt.desktop/contents/';
const config = () => ({
    writeConfig(key, value) { this[this.currentConfigGroup.join('/') + '/' + key] = value; }
});
const screens = [config(), config()];
const panels = [];
function Panel() {
    panels.push(this);
    this.widgets = [];
    this.addWidget = id => {
        const item = {id, ...config()};
        this.widgets.push(item);
        return item;
    };
}
vm.runInNewContext(fs.readFileSync(base + 'layouts/org.kde.plasma.desktop-layout.js', 'utf8'), {
    Panel, gridUnit: 18, currentActivity: () => 'test',
    desktopsForActivity(id) { assert.equal(id, 'test'); return screens; }
});
assert.equal(panels.length, 1);
const [panel] = panels;
assert.equal(panel.location, 'top');
assert.equal(panel.floating, false);
assert.equal(panel.height, 38);
assert.deepEqual(panel.widgets.map(w => w.id), [
    'org.kde.plasma.kickoff', 'org.kde.plasma.pager', 'org.kde.plasma.taskmanager',
    'org.kde.plasma.systemtray', 'org.kde.plasma.digitalclock', 'org.takt.folio.tray'
]);
assert.equal(panel.widgets[2]['General/showOnlyCurrentDesktop'], true);
assert.equal(panel.widgets[4]['Appearance/fontWeight'], 600);
assert.ok(fs.existsSync(data + '/plasma/plasmoids/org.takt.folio.tray/contents/ui/main.qml'));
for (const screen of screens) {
    assert.equal(screen.wallpaperPlugin, 'org.kde.color');
    assert.equal(screen['Wallpaper/org.kde.color/General/Color'], '#708090');
}
const defaults = fs.readFileSync(base + 'defaults', 'utf8');
assert.ok(defaults.includes('Theme=org.takt.desktop'));
assert.ok(defaults.includes('LayoutName=org.takt.switcher'));
