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
# the wallpaper plugin cannot resolve a bare package name written into a containment
m = re.search(r'var image = "file:///(usr/share/wallpapers/[^"]+)"', layout)
if not m or not pathlib.Path(m.group(1), "metadata.json").is_file(): print("layout wallpaper is not a path to a shipped wallpaper"); bad += 1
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
# splash: Splash.qml loads only files that are shipped, the file names and layouts earlier releases loaded are still there (with the
# current art), and nothing of the retired five-ray / Win11 art is left anywhere in the package (recognised by content, not by name)
import hashlib
from PIL import Image
splash = lnf / "splash"
used = set(re.findall(r'"(images/[A-Za-z0-9._-]+)"', (splash / "Splash.qml").read_text()))
have = {str(f.relative_to(splash)) for f in (splash / "images").iterdir()}
if not used <= have: print("splash loads files that are not shipped:", sorted(used - have)); bad += 1
want = {"images/intro-sheet.png": (960, 1200), "images/loop-sheet.png": (960, 1360), "images/logo-sprite.png": (960, 1200),
        "images/background.jpg": (3840, 2400)}
for name, size in want.items():
    try:
        if Image.open(splash / name).size != size: print("wrong size", name); bad += 1
    except Exception as e: print("unreadable", name, e); bad += 1
for name in ("images/kde.svg", "images/rectangle.svg"):
    if name not in have: print("missing compatibility file", name); bad += 1
if 'viewBox="0 0 200 200"' not in (splash / "images/kde.svg").read_text(): print("kde.svg must stay 200x200"); bad += 1
RETIRED = {
    "0305c7e15c86ca7813d038e6ef769b8dc57425cfd41ae6e5f28a91991eba9b23": "Splash.qml.A",
    "755897b4563cd5a63a7b88ece4beebac3b5edc32980a4c639e8d7e299ffbd2ce": "Splash.qml.B",
    "a9582bffc00ad7edafb830c7b162a158f8a3c838165f6150974232c04e65c1cf": "Splash.qml.C",
    "d54262032574b15ccf541e40fa13475ffb39d8682c19383e917f3ed5e8bbca71": "background.jpg",
    "fa2541be167565f95a3058866d7b973931d9e7070d41778b531068e80926d770": "logo-sprite.png",
    "d55e7ae467c7091e0e7997e585957772100e1bc7b44dc7db7f58da3cf115cea1": "kde.svg",
    "db6fffa86cdd5aeb766b463b4b4b9bc42e301c3bdd760cdcc7f61dacb56f09ff": "splash.png"}
for f in pathlib.Path("usr").rglob("*"):
    if f.is_file() and hashlib.sha256(f.read_bytes()).hexdigest() in RETIRED: print("retired splash content:", f, RETIRED[hashlib.sha256(f.read_bytes()).hexdigest()]); bad += 1

sys.exit(1 if bad else 0)
PY

# activationTogglesExpanded belongs to PlasmoidItem itself; as an attached Plasmoid.* property the widget fails to load.
! grep -rn 'Plasmoid\.activationTogglesExpanded' usr/share/plasma/plasmoids || { echo "start menu would not load"; exit 1; }
