# Slither Out — Snake Escape Puzzle (iOS, Flutter)

<p align="center">
  <img src="assets/branding/app_icon_1024.png" width="160" alt="Slither Out icon">
</p>

**Slither Out** is a calm, original snake-escape puzzle for iPhone and iPad.
Colourful snakes are tangled on a grid. Tap a snake and it slides straight
ahead in the direction its head points. If the way is clear it slithers off the
board; if another snake or a stone is in the way it bumps and comes back.
Free every snake in the right order to clear the level.

- 100 hand-tuned, machine-verified levels in 5 difficulty bands
- Free boosters: **Hint**, **Path Vision**, **Undo**, **Restart**
- Original graphics (all drawn in code) and original synthesised sounds/music
- **No ads, no analytics, no tracking, no accounts, no in-app purchases,
  no network access.** Works fully offline. Progress is stored only on the
  device.

| iPhone | | | |
|---|---|---|---|
| <img src="store/screenshots/iphone-6.9/01_home.png" width="180"> | <img src="store/screenshots/iphone-6.9/02_gameplay.png" width="180"> | <img src="store/screenshots/iphone-6.9/03_path_vision.png" width="180"> | <img src="store/screenshots/iphone-6.9/06_complete.png" width="180"> |

| iPad | | |
|---|---|---|
| <img src="store/screenshots/ipad-13/02_gameplay.png" width="240"> | <img src="store/screenshots/ipad-13/05_levels.png" width="240"> | <img src="store/screenshots/ipad-13/07_privacy.png" width="240"> |

---

## Contents

1. [Features](#features)
2. [Project structure](#project-structure)
3. [How the puzzle engine works](#how-the-puzzle-engine-works)
4. [Levels](#levels)
5. [Run on a simulator or iPhone](#run-on-a-simulator-or-iphone)
6. [Tests](#tests)
7. [Build and upload a release](#build-and-upload-a-release)
8. [App Store material](#app-store-material)
9. [Privacy and dependency audit](#privacy-and-dependency-audit)
10. [Tools](#tools)

---

## Features

| Screen | What it does |
|---|---|
| Splash | Animated logo while levels load (retry if loading fails) |
| Home | Stars and completion count, current level, Play / Levels / Settings, quick sound & haptic toggles |
| Level selection | 100 levels grouped by difficulty, stars per level, locked/unlocked/current state |
| Gameplay | Board, progress bar, star preview, tutorial tips on levels 1–3, booster bar |
| Pause | Resume, restart, level list, home, sound toggles |
| Level complete | 1–3 animated stars, confetti, Next / Replay / Home |
| Settings | Sound, music, haptics, How to play, Privacy, Progress reset, About |

**Gameplay rules**

- A snake moves only along the direction its head is facing.
- Its own body, other snakes and stones block the way.
- A blocked tap shows a bump animation plus a red marker on the blocking cell.
- Stars: no bumps = 3★, up to two bumps = 2★, otherwise 1★. Boosters never cost stars.

**Boosters (always free)**

- **Hint** – glows a snake that can leave now (preferring the one that frees the most others).
- **Path Vision** – arm it, then tap a snake to see its route and what blocks it. Press-and-hold any snake does the same.
- **Undo** – brings the last escaped snake back.
- **Restart** – resets the level.

**Polish**: 60 fps `Ticker`-driven animation, shaded 3D-style snakes with eyes
that follow the heading, shadows, particles, confetti, haptics, ambient audio
session (does not stop the user's music), safe areas, iPhone SE → iPad Pro 13"
layouts, Dynamic Type clamped to keep layouts intact, semantic labels on icon
buttons.

## Project structure

```
lib/
  main.dart                 # portrait lock, system UI
  app.dart                  # MaterialApp, AppScope, lifecycle → audio pause
  core/                     # colours, constants, theme, geometry, routes
  models/                   # SnakeModel, LevelModel, GameState
  game/
    engine/                 # pure-Dart puzzle logic (no Flutter imports)
      collision_detector.dart
      path_validator.dart   # escape route + what blocks it
      level_validator.dart  # structure + solvability check
      game_engine.dart      # tap, undo, restart, hint
      level_generator.dart  # deterministic seeded generator
    rendering/              # SnakeTrack, SnakePainter, BoardAnimator, GameBoard
    widgets/                # grid + stone painters
    game_controller.dart    # glue: engine + animation + sound + haptics
  services/                 # local storage, sound, haptics, level repository
  screens/                  # splash, home, levels, gameplay, pause, complete, settings
  widgets/                  # buttons, level card, logo, decorative snake, confetti
assets/
  levels/levels.json        # 100 levels
  audio/                    # original WAV effects + AAC music loop
  branding/app_icon_1024.png
ios/Runner/
  AudioBridge.swift         # tiny AVAudioPlayer bridge (MethodChannel)
  PrivacyInfo.xcprivacy     # privacy manifest: no tracking, no data collected
test/                       # 53 unit/widget tests
tool/                       # level, sound, icon generators; screenshot helper
store/                      # App Store listing, privacy policy, screenshots
docs/                       # GitHub Pages: privacy policy + support pages
```

## How the puzzle engine works

- The board is a `w × h` grid. Each snake is a list of cells, head first, plus
  a direction. Walls (stones) are fixed cells.
- **PathValidator** walks from the head in the snake's direction until it
  leaves the board (escape) or hits an occupied cell (blocked — reports the cell
  and which snake or stone).
- Removing a snake only ever frees cells, so the puzzle is *monotone*: a snake
  that can escape now can still escape later. That means a greedy pass
  ("remove any free snake, repeat") decides solvability exactly, there are no
  dead ends, and any free snake is a correct hint.
- **LevelValidator** checks structure (in bounds, contiguous bodies, no
  overlaps, head direction not into its own neck, valid colours) and runs the
  greedy solve to produce a solution and a "depth" (number of rounds).
- **LevelGenerator** builds levels from a fixed seed per level number using
  random walks, repairs stuck snakes, fills space, avoids same-colour
  neighbours and keeps the best of 40 candidates by depth and fill.

## Levels

| Levels | Band | Board | Snakes |
|---|---|---|---|
| 1–20 | Beginner | 4×5 → 6×8 | 2–14 |
| 21–40 | Easy | 6×8 – 7×9 | 10–19 |
| 41–60 | Medium | 7×9 – 8×11 | 13–19 |
| 61–80 | Hard | 8×11 – 9×12 | 16–23 |
| 81–100 | Expert | 9×12 – 10×14 | 18–28 |

`assets/levels/levels.json` format:

```json
{"version":1,"levels":[{"n":1,"w":4,"h":5,"walls":[],
  "snakes":[{"cells":[[1,1],[1,2],[1,3]],"dir":"up","color":0}, …]}]}
```

Regenerate (deterministic, prints validation for every level):

```bash
dart run tool/generate_levels.dart
```

The test `test/levels/level_pack_test.dart` re-validates all 100 levels, plays
every one through the engine, completes each using only hints, checks layouts
are unique and that the asset matches the generator.

## Run on a simulator or iPhone

Requirements: macOS, Xcode 16+ (tested with Xcode 27), Flutter 3.35+ (tested
with Flutter 3.47 stable), CocoaPods.

```bash
flutter pub get
flutter run                     # picks a booted simulator or connected device
```

On a physical iPhone: open `ios/Runner.xcworkspace` in Xcode → *Runner* target
→ *Signing & Capabilities* → choose your Team, then `flutter run --release`.

### Android (optional)

The game also runs on Android (tested on a Samsung Galaxy S10, Android 12).
`android/app/src/main/kotlin/.../MainActivity.kt` holds the Android twin of the
audio bridge (SoundPool + MediaPlayer). No permissions are requested.

```bash
flutter build apk --release --target-platform android-arm64
flutter install            # or: adb install build/app/outputs/flutter-apk/app-release.apk
```

The Android application ID is `com.musadiqzaib.slitherout`. Before publishing
on Google Play, add your own release signing key.

## Tests

```bash
flutter analyze
flutter test
```

53 tests cover movement, collision, path validation, solvability, level
completion, undo, restart, storage (incl. corrupt data), unlocking, the full
level pack, the game controller and responsive layouts on iPhone SE, iPhone 16,
iPhone 16 Pro Max and iPad Pro 13".

## Build and upload a release

1. **Bundle ID** – `com.musadiqzaib.slitherout`, team Musadiq Zaib
   (`Y7383MZ2UP`). The app record must exist in App Store Connect first.
2. **Version** – `version: 1.0.0+1` in `pubspec.yaml` (bump the `+build`
   number for each upload).
3. **Archive** (unsigned; the team has no registered devices, so signing
   happens at export):
   ```bash
   flutter build ios --release --no-codesign
   cd ios && xcodebuild -workspace Runner.xcworkspace -scheme Runner \
     -configuration Release -destination "generic/platform=iOS" \
     -archivePath ../build/ios/SlitherOut.xcarchive archive \
     CODE_SIGNING_ALLOWED=NO && cd ..
   ```
4. **Sign and upload** to App Store Connect (uses the Xcode-signed-in account):
   ```bash
   xcodebuild -exportArchive -archivePath build/ios/SlitherOut.xcarchive \
     -exportOptionsPlist tool/ExportOptions.plist -exportPath build/ios/export \
     -allowProvisioningUpdates
   ```
5. Or open the archive in Xcode Organizer → *Distribute App* → *App Store Connect*.
6. In App Store Connect, fill in the listing from
   [`store/APP_STORE_LISTING.md`](store/APP_STORE_LISTING.md), upload the
   screenshots, answer App Privacy with **Data Not Collected**, and submit.

Already configured in `ios/`: display name *Slither Out*, app icon (all
sizes, no alpha), launch screen, portrait only, iPad full-screen,
`ITSAppUsesNonExemptEncryption = NO`, category *Puzzle Games*, privacy
manifest, no usage-description keys, no background modes, no entitlements.

> App Review is decided by Apple. This project is built to follow the
> guidelines, but approval cannot be guaranteed.

## App Store material

| File | Contents |
|---|---|
| [`store/APP_STORE_LISTING.md`](store/APP_STORE_LISTING.md) | Name, subtitle, promotional text, description, keywords, category, age rating answers, App Privacy answers, review notes, URLs |
| [`store/PRIVACY_POLICY.md`](store/PRIVACY_POLICY.md) | Privacy policy (also at `docs/privacy.html` for GitHub Pages) |
| [`store/keywords.txt`](store/keywords.txt) | Keyword field (≤100 characters) |
| `store/screenshots/iphone-6.9/` | 7 screenshots, 1320×2868 (iPhone 6.9") |
| `store/screenshots/ipad-13/` | 7 screenshots, 2064×2752 (iPad 13") |
| `assets/branding/app_icon_1024.png` | 1024×1024 marketing icon |

**Privacy policy / support URL**: enable GitHub Pages for this repository
(Settings → Pages → *Deploy from branch* → `main` / `docs`). The pages will be at
`https://sameer348.github.io/SLITCHER-OUT/privacy.html` and
`https://sameer348.github.io/SLITCHER-OUT/`.

## Privacy and dependency audit

| Check | Result |
|---|---|
| Dart dependencies | `flutter`, `shared_preferences` (first-party Flutter plugin) only |
| iOS plugins / pods | `shared_preferences_foundation` only |
| Ads SDKs (AdMob, Unity, AppLovin, …) | none |
| Analytics / crash reporting / Firebase | none |
| Network code (`http`, sockets, URLs) | none |
| Accounts, login, email, phone | none |
| Permissions / usage descriptions in Info.plist | none |
| Tracking (ATT) | not used, `NSPrivacyTracking = false` |
| In-app purchases / subscriptions | none |
| Background modes | none |
| Data stored | level stars, unlocked level, last level, sound/music/haptic settings – on device only (`UserDefaults`, declared reason `CA92.1`) |

## Tools

| Tool | Purpose |
|---|---|
| `tool/generate_levels.dart` | Generate + validate `assets/levels/levels.json` |
| `tool/generate_sounds.py` | Synthesise the original sound effects and music loop |
| `tool/render_assets_test.dart` | Render the app icon and launch image with the game's own painter (`flutter test tool/render_assets_test.dart`) |
| `tool/make_icons.py` | Resize the icon into every `AppIcon.appiconset` size |
| `tool/seed_sim.sh` | Install the simulator build with demo progress for store screenshots |

## License

© 2026 Sameer. All rights reserved. Game design, code, graphics and audio are
original to this project.
