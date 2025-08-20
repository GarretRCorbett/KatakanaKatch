Katakana Katch (Godot 4 mobile game)
====================================

Short description
-----------------
Katakana Katch is a small Godot 4 mobile game that helps players learn and practise Japanese katakana by catching falling characters. It is designed for mobile devices (touch-first) but can be played in the editor using mouse emulation.

Project layout
--------------
- `scenes/` - Godot scenes (main menu, game, reference, etc.)
- `scripts/` - GDScript sources: `collector.gd`, `katakana_spawner.gd`, `katakana_data.gd`, `score_manager.gd`, `save_manager.gd`, etc.
- `assets/` - images and sprites
- `fonts/` - fonts used in the game
- `project.godot` - Godot project file

Quick start (development)
-------------------------
1. Open Godot 4 and open this project folder.
2. Autoload singletons (Project > Project Settings > Autoload):
   - `KatakanaData` -> `scripts/katakana_data.gd`
   - `SaveManager` -> `scripts/save_manager.gd`
   - `ScoreManager` -> `scripts/score_manager.gd` (optional but recommended)
3. Run `scenes/main_game.tscn` or the main scene from the editor.
4. For testing touch in the editor: Project > Input Devices > Emulate Touch From Mouse.

Exporting to Android (notes)
----------------------------
- Build artifacts (APK/AAB) and keystores should not be committed to source control.
- Add your Android keystore (.jks or .keystore) locally and configure export presets via Godot's Export window.
- On Android, `user://` maps to the app's files directory (usually `/data/data/<package>/files/`). Use `SaveManager` to read/write `user://savegame.cfg`.

Signing the export
-------------------
You must sign your Android builds before publishing. Create a keystore locally (do not commit it):

```bash
keytool -genkeypair -v -keystore katakana-katch.jks -storetype JKS -alias katakana_katch -keyalg RSA -keysize 2048 -validity 10000
```

Use that keystore in Godot's Export dialog or via your CI when signing packages.

AAB → APK (bundletool)
-----------------------
Google Play accepts Android App Bundles (`.aab`). To produce an APK for local testing from an AAB, use Google's bundletool:

- Download: https://github.com/google/bundletool/releases
- Build universal APKS from the bundle (example):

```bash
java -jar bundletool-all-1.18.1.jar build-apks --bundle=KatakanaKatch.aab --output=KatakanaKatch.apks --mode=universal --ks katakana-katch.jks --ks-key-alias katakana_katch
```

- Unzip the generated `.apks` file to extract the APK(s):

```bash
unzip KatakanaKatch.apks -d apks
```

The `apks/` folder will contain one or more APK files (e.g., `universal.apk`) you can install on a device for testing.

Persistence & autoloads
-----------------------
- `SaveManager` uses `user://savegame.cfg` to persist unlocked levels and high scores.
- `ScoreManager` centralizes scoring and unlock logic (10 points per level by default).
- `KatakanaData` contains the canonical katakana grid and progression arrays.

Where to find the save file
--------------------------
- Desktop: `user://` resolves under your OS (Godot prints exact path when saving).
- Android: use `adb shell run-as <package.name> ls /data/data/<package.name>/files` or pull the file with `adb pull` if you need the file for debugging.

Contributing
------------
- Create a feature branch for larger changes.
- Keep exported binaries, keystores, and large build artifacts out of git.

License
-------
- Add your project's license here (e.g., MIT, Apache-2.0).

Contact
-------
- For implementation help or edits, open an issue or contact the maintainer.
