#!/bin/sh
# every JSON metadata file parses and the global theme names parts that exist
cd "$(dirname "$0")/.." || exit 1
python3 - <<'PY'
import json, pathlib, re, sys
bad = 0
for f in pathlib.Path("usr").rglob("metadata.json"):
    try: json.loads(f.read_text())
    except Exception as e: print("bad json", f, e); bad += 1
lnf = pathlib.Path("usr/share/plasma/look-and-feel/com.sunshineos.sunshine/contents")
layout = (lnf / "layouts/org.kde.plasma.desktop-layout.js").read_text()
for plugin in set(re.findall(r'"(com\.sunshineos\.[a-z]+)"', layout)):
    if not pathlib.Path("usr/share/plasma/plasmoids/" + plugin).is_dir(): print("layout names a missing widget", plugin); bad += 1
if not pathlib.Path("usr/share/plasma/desktoptheme/Sunshine").is_dir(): bad += 1
# every sunshine-* icon the layout or widgets ask for is shipped by this package
asked = set()
for f in list(pathlib.Path("usr/share/plasma").rglob("*.js")) + list(pathlib.Path("usr/share/plasma").rglob("*.qml")) + list(pathlib.Path("usr/share/plasma/plasmoids").rglob("metadata.json")):
    asked |= set(re.findall(r'(?:source:|Plasmoid\.icon:|"Icon":|writeConfig\("icon",)\s*"(sunshine-[a-z0-9-]+)"', f.read_text()))
for name in asked:
    if not list(pathlib.Path("usr/share/icons/hicolor").glob("*/apps/" + name + ".*")): print("missing icon", name); bad += 1
# widgets that sit on theme surfaces take their text colour from the theme
for w in ("updates", "graphs"):
    t = pathlib.Path("usr/share/plasma/plasmoids/com.sunshineos.%s/contents/ui/main.qml" % w).read_text()
    if re.search(r'(?<![A-Za-z])Text\s*\{[^}]*color:\s*"', t): print("hard-coded text colour in", w); bad += 1
# shell selection: HighlightedText must also read on the plain window colour (stock applets draw it on translucent tints)
import configparser
c = configparser.ConfigParser(interpolation=None, strict=False); c.read("usr/share/plasma/desktoptheme/Sunshine/colors")
def lum(sec, key):
    v = [int(x) / 255 for x in c[sec][key].split(",")]
    v = [x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4 for x in v]
    return .2126 * v[0] + .7152 * v[1] + .0722 * v[2]
for bg in (("Colors:Selection", "backgroundnormal"), ("Colors:Window", "backgroundnormal")):
    a, b = sorted((lum("Colors:Selection", "foregroundnormal"), lum(*bg)), reverse=True)
    if (a + .05) / (b + .05) < 4.5: print("low contrast: shell selection text on", bg[0]); bad += 1
# splash: it uses exactly the images it ships, and the retired five-ray sheet is gone from the whole package
splash = lnf / "splash"
used = set(re.findall(r'"(images/[A-Za-z0-9._-]+)"', (splash / "Splash.qml").read_text()))
have = {str(f.relative_to(splash)) for f in (splash / "images").iterdir()}
if used != have: print("splash images: used", sorted(used), "shipped", sorted(have)); bad += 1
for f in pathlib.Path("usr").rglob("*"):
    if f.name.startswith("logo-sprite") or (f.suffix in (".qml", ".js") and "logo-sprite" in f.read_text()): print("retired splash art:", f); bad += 1
sys.exit(1 if bad else 0)
PY
