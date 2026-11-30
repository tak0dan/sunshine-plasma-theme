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
sys.exit(1 if bad else 0)
PY
