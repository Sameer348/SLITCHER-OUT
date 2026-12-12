# App Store Connect — Slither Out

Copy these fields into App Store Connect. Character limits are Apple's.

## App information

| Field | Value |
|---|---|
| App name (≤30) | `Slither Out: Snake Escape` (25) |
| Subtitle (≤30) | `Calm offline snake puzzles` (26) |
| Bundle ID | `com.musadiqzaib.slitherout` (team Musadiq Zaib, `Y7383MZ2UP`) |
| SKU | `slitherout-ios-001` |
| Primary language | English (U.S.) |
| Primary category | Games → Puzzle |
| Secondary category | Games → Family *(optional; or Board)* |
| Price | Free (no in-app purchases) |
| Availability | All territories |
| Devices | iPhone and iPad |
| Copyright | `2026 Sameer` |
| Version | 1.0.0 (build 1) |

## URLs

| Field | Value |
|---|---|
| Privacy Policy URL | `https://sameer348.github.io/SLITCHER-OUT/privacy.html` |
| Support URL | `https://sameer348.github.io/SLITCHER-OUT/` |
| Marketing URL (optional) | `https://github.com/Sameer348/SLITCHER-OUT` |

Enable GitHub Pages first: repository *Settings → Pages → Deploy from a branch →
`main` / `/docs`*. Until Pages is live you can use
`https://github.com/Sameer348/SLITCHER-OUT/blob/main/store/PRIVACY_POLICY.md`.

## Promotional text (≤170)

```
Untangle colourful snakes and slide them off the board. 100 relaxing puzzles, free hints, no ads, no tracking and no internet needed.
```

## Description (≤4000)

```
Slither Out is a calm, satisfying puzzle about untangling colourful snakes.

Every snake can only slide straight ahead, in the direction its head points. Tap a snake and it slithers off the board – unless another snake or a stone is in the way. Then it bumps and wiggles back. Work out the right order and free them all.

EASY TO LEARN, HARD TO PUT DOWN
• One simple rule: snakes move where their heads point
• 100 hand-tuned levels, from gentle warm-ups to tangled expert boards
• Five difficulty bands: Beginner, Easy, Medium, Hard and Expert
• Every level is checked by a solver, so each one can be cleared
• Earn up to three stars by clearing a board without bumps

HELP WHEN YOU WANT IT – ALWAYS FREE
• Hint lights up a snake that can leave right now
• Path Vision shows where a snake will go and what blocks it
• Undo brings the last snake back
• Restart a level any time

A RELAXING EXPERIENCE
• Bright, hand-drawn style snakes with playful eyes
• Smooth 60 fps animation, gentle sounds and soft haptics
• Original background music – or turn it off
• No timers and no lives – play at your own pace
• Looks great on iPhone and iPad

RESPECTS YOUR PRIVACY
• No ads
• No tracking and no analytics
• No account, no login, no personal data
• No in-app purchases or subscriptions
• Works fully offline – your progress stays on your device

Pick it up for a minute or an hour. Slide, think, and Slither Out!
```

## Keywords (≤100, comma separated, no spaces)

```
puzzle,maze,logic,brain,untangle,arrow,relaxing,no ads,worm,jam,unblock,teaser,mind,tap,grid
```
(92 characters — also in `keywords.txt`.) Words already in the app name and
subtitle (snake, escape, slither, calm, offline puzzles) are indexed by Apple
automatically, so they are not repeated here.

## What's New (version 1.0.0)

```
First release: 100 snake escape puzzles, free hints, Path Vision and undo. No ads, no tracking, fully offline.
```

## Screenshots

| Display | Folder | Size | Files |
|---|---|---|---|
| iPhone 6.9" | `screenshots/iphone-6.9/` | 1320 × 2868 | 01 home, 02 gameplay, 03 path vision, 04 hint, 05 levels, 06 level complete, 07 privacy |
| iPad 13" | `screenshots/ipad-13/` | 2064 × 2752 | same set |

App Store Connect scales the 6.9" iPhone and 13" iPad sets down for smaller
devices. Upload in the order above (first three are shown in search results).

## App icon

`assets/branding/app_icon_1024.png` (1024 × 1024, no transparency). It is also
inside the build (`ios/Runner/Assets.xcassets/AppIcon.appiconset`).

## App Privacy (nutrition label)

*Data Collection* → **No, we do not collect data from this app.**
Result shown on the store: **Data Not Collected**.

Reasoning: the app has no network code, no SDKs, no accounts and no analytics.
Level progress and settings are stored locally in `UserDefaults` and never
leave the device.

Tracking: **No** (no App Tracking Transparency prompt is used or needed).

## Age rating questionnaire

Answer **None** to every content question (violence, horror, mature themes,
profanity, gambling, contests, medical, alcohol/drugs, sexual content, etc.).
Unrestricted web access: **No**. User-generated content: **No**. Messaging /
chat: **No**. Advertising: **No**. In-app purchases: **No**.
Expected rating: **4+**.

## Export compliance

`ITSAppUsesNonExemptEncryption = NO` is set in `Info.plist`, so App Store
Connect will not ask. The app uses no encryption.

## Content rights

The app contains no third-party content. All code, graphics and audio are
original to this project.

## App Review information

| Field | Value |
|---|---|
| Sign-in required | No |
| Demo account | Not needed |
| Contact | *(your name, phone and email – only visible to Apple)* |

Notes for the reviewer:

```
Slither Out is a single-player offline puzzle game. No account, no network access, no ads, no analytics and no in-app purchases.

How to play: tap a snake to slide it forward in the direction its head points. If the way is blocked it bumps back. Clear all snakes to finish the level. Levels unlock in order; the Hint button (bulb) always shows a snake that can leave, so any level can be completed quickly.

Progress and settings are stored on the device only. Settings → Privacy explains this inside the app.
```

## Release checklist

- [x] Bundle ID `com.musadiqzaib.slitherout`, team Musadiq Zaib (`Y7383MZ2UP`)
- [ ] Create the app record in App Store Connect with that bundle ID
- [ ] Enable GitHub Pages (`/docs`) so the privacy/support URLs work
- [ ] `flutter build ipa --release` and upload via Xcode Organizer or Transporter
- [ ] Fill in the fields above, upload screenshots, set price Free
- [ ] App Privacy → Data Not Collected; Age rating → 4+
- [ ] Submit for review (approval is Apple's decision)
