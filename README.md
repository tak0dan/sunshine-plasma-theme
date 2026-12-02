# sunshine-plasma-theme

The Sunshine Plasma 6 Global Theme 4.0, a standalone theme (its own SVGs for every widget, no fallback art from another Plasma style): Plasma style, colour scheme, Aurorae window decoration, the Sunshine widgets (start menu, updates,
graphs), the flower wallpaper and the desktop layout (top bar in three solid parts with the clock exactly centred, weather and user on the
left, graphs on the right; bottom bar with the start menu and launchers). Apply: `lookandfeeltool --apply com.sunshineos.sunshine`.

Colours: applications use `SunshineDark.colors` (pastel selection, dark text). The Plasma shell uses the theme's own `colors` file,
whose Selection group is white on deep orange, because stock applets draw selected text on translucent tints.

The theme ships the `sunshine-menu` icon in hicolor (scalable). The application widget style stays Breeze; no icon or cursor theme is set.

The start-up splash plays the website's hero animation (nine rays). It loads `splash/images/intro-sheet.png` and `loop-sheet.png`
(the website's sheets: 80 x 80 pixel frames, 12 per row). Earlier releases loaded other files; they stay at their old paths, in the layout
those versions expect, with the current art, so an older `Splash.qml` copy still shows the nine-ray logo: `logo-sprite.png`, `background.jpg`,
`kde.svg`, `rectangle.svg`. `tools/make-compat-art.py` draws them. `tests/run.sh` fails if any retired file (by content) is back.

Extra wallpapers (`usr/share/wallpapers/SunshineOS-*`: watermarked, ASCII, black and red, logo) are selectable in Plasma; the Hyprland
picker finds them under `Pictures/Wallpapers/SunshineOS` (a link in `/etc/skel`, so for accounts created after installing) and in
`/usr/share/backgrounds/sunshineos`. Their licence (SunshineOS Image License: personal non-profit use, sharing links, non-profit FOSS platforms and forks) is in `usr/share/licenses/sunshine-plasma-theme/WALLPAPERS-LICENSE`.
The default wallpaper is unchanged.

Tests: `tests/run.sh`.
