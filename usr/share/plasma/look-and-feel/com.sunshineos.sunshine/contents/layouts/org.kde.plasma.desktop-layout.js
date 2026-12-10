// Sunshine's full Plasma layout belongs to its Global Theme package. Applying
// another theme may replace it; applying Sunshine again recreates it.
// A bare package name is only resolved in the "defaults" file; the wallpaper plugin needs a path here.
var image = "file:///usr/share/wallpapers/SunshineOS-Gate-Dawn/";
for (var desktop of desktopsForActivity(currentActivity())) {
    desktop.wallpaperPlugin = "org.kde.image";
    desktop.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    desktop.writeConfig("Image", image);
}

for (var oldPanel of panels()) oldPanel.remove();

var bottom = new Panel;
bottom.location = "bottom";
bottom.floating = false;
bottom.alignment = "center";
bottom.height = 48;
bottom.hiding = "none";
bottom.lengthMode = "fill";
bottom.addWidget("org.kde.plasma.panelspacer");
var launcher = knownWidgetTypes.includes("com.sunshineos.startmenu")
    ? bottom.addWidget("com.sunshineos.startmenu")
    : bottom.addWidget("org.kde.plasma.kickoff");
launcher.globalShortcut = "Meta";
launcher.currentConfigGroup = ["General"];
launcher.writeConfig("icon", "sunshine-menu");
var launchers = [
    "applications:sunshine-store.desktop", "applications:org.kde.dolphin.desktop",
    "applications:firefox.desktop", "applications:org.kde.konsole.desktop",
    "applications:org.kde.kate.desktop", "applications:sunshine-welcome.desktop"
];
var tasks = bottom.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", launchers);
bottom.addWidget("org.kde.plasma.panelspacer");
bottom.addWidget(knownWidgetTypes.includes("com.sunshineos.updates")
    ? "com.sunshineos.updates" : "org.kde.plasma.marginsseparator");
bottom.addWidget("org.kde.plasma.systemtray");
bottom.addWidget("org.kde.plasma.digitalclock");
bottom.addWidget("org.kde.plasma.showdesktop");
