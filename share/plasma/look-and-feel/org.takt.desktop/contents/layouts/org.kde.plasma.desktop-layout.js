// Explicit layout opt-in only. Use Plasma's applets, including its native task menus.
var panel = new Panel;
panel.location = "top";
panel.floating = false;
panel.height = 2 * Math.ceil(Math.max(38, gridUnit * 2) / 2);

var launcher = panel.addWidget("org.kde.plasma.kickoff");
launcher.currentConfigGroup = ["General"];
launcher.writeConfig("icon", "application-menu");
var pager = panel.addWidget("org.kde.plasma.pager");
pager.currentConfigGroup = ["General"];
pager.writeConfig("showWindowOutlines", false);
pager.writeConfig("showWindowIcons", false);
var tasks = panel.addWidget("org.kde.plasma.taskmanager");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("maxStripes", 1);
tasks.writeConfig("onlyGroupWhenFull", false);
tasks.writeConfig("showOnlyCurrentDesktop", true);
var tray = panel.addWidget("org.kde.plasma.systemtray");
tray.currentConfigGroup = ["General"];
tray.writeConfig("hiddenItems", ["org.kde.plasma.clipboard", "org.kde.kdeconnect", "org.kde.plasma.mediacontroller"]);
var clock = panel.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", false);
clock.writeConfig("autoFontAndSize", false);
clock.writeConfig("fontFamily", "IBM Plex Sans");
clock.writeConfig("fontStyleName", "SemiBold");
clock.writeConfig("fontWeight", 600);
clock.writeConfig("fontSize", 11);
panel.addWidget("org.takt.folio.tray");

// Use the native color plugin on every screen of this activity. No image
// path, monitor size, personal launcher, or dashboard instance is required.
var screens = desktopsForActivity(currentActivity());
for (var i = 0; i < screens.length; ++i) {
    var desktop = screens[i];
    desktop.wallpaperPlugin = "org.kde.color";
    desktop.currentConfigGroup = ["Wallpaper", "org.kde.color", "General"];
    desktop.writeConfig("Color", "#708090");
}
