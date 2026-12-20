const panel = new Panel();
const panelScreen = panel.screen;

panel.location = "bottom";
panel.floating = true;
panel.hiding = "none";
panel.height = 2 * Math.round((gridUnit * 2.4) / 2);

// Center and bound panel width on ultrawide (e.g. 3440x1440) displays
if (panel.formFactor === "horizontal") {
	const geo = screenGeometry(panelScreen);
	const maxAspectRatio = 16 / 9;
	const maxWidth = Math.ceil(geo.height * maxAspectRatio);

	if (geo.width > maxWidth) {
		panel.alignment = "center";
		panel.minimumLength = Math.round(maxWidth * 0.75);
		panel.maximumLength = maxWidth;
	}
}

const kickoff = panel.addWidget("org.kde.plasma.kickoff");
kickoff.currentConfigGroup = ["General"];
kickoff.writeConfig("icon", "/usr/share/icons/cachyos.svg");

panel.addWidget("org.kde.plasma.pager");

const icontasks = panel.addWidget("org.kde.plasma.icontasks");
icontasks.currentConfigGroup = ["General"];
icontasks.writeConfig("launchers", [
	"applications:systemsettings.desktop",
	"preferred://filemanager",
	"preferred://browser",
]);

panel.addWidget("org.kde.plasma.marginsseparator");

const langIds = [
	"as",
	"bn",
	"bo",
	"brx",
	"doi",
	"gu",
	"hi",
	"ja",
	"kn",
	"ko",
	"kok",
	"ks",
	"lep",
	"mai",
	"ml",
	"mni",
	"mr",
	"ne",
	"or",
	"pa",
	"sa",
	"sat",
	"sd",
	"si",
	"ta",
	"te",
	"th",
	"ur",
	"vi",
	"zh_CN",
	"zh_TW",
];

if (langIds.indexOf(languageId) !== -1) {
	panel.addWidget("org.kde.plasma.kimpanel");
}

panel.addWidget("org.kde.plasma.systemtray");
const controlStation = panel.addWidget("KdeControlStation");
controlStation.currentConfigGroup = [];
controlStation.writeConfig("popupWidth", 560);
controlStation.writeConfig("popupHeight", 400);
controlStation.currentConfigGroup = ["Appearance"];
controlStation.writeConfig("layout", 2);
controlStation.writeConfig("transparency", true);
controlStation.writeConfig("transparencyLevel", 38);
controlStation.writeConfig("showBorders", true);
controlStation.writeConfig("animations", true);
controlStation.writeConfig("darkTheme", "N0vaGlassDark");
controlStation.writeConfig("showKDEConnect", false);
controlStation.writeConfig("showNightLight", false);
controlStation.writeConfig("volume_widget_flat", true);
controlStation.writeConfig("volume_widget_thin", true);
controlStation.writeConfig("volume_widget_title", false);
controlStation.writeConfig("brightness_widget_flat", true);
controlStation.writeConfig("brightness_widget_thin", true);
controlStation.writeConfig("brightness_widget_title", false);
panel.addWidget("org.kde.plasma.digitalclock");
panel.addWidget("org.kde.plasma.showdesktop");

const desktopsArray = desktopsForActivity(currentActivity());
for (let i = 0; i < desktopsArray.length; i++) {
	desktopsArray[i].wallpaperPlugin = "org.kde.image";
}
