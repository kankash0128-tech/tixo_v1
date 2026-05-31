# Tixo — Developer Setup & Store Submission Guide

## 1. Prerequisites

| Tool | Version | Notes |
|------|---------|-------|
| Flutter SDK | ≥ 3.16 | Install via https://flutter.dev/docs/get-started |
| Dart SDK | ≥ 3.0 | Included with Flutter |
| Android Studio | Latest | For Android builds & emulator |
| Xcode | ≥ 15 | macOS only, required for iOS builds |
| CocoaPods | ≥ 1.14 | `sudo gem install cocoapods` |

---

## 2. First-time Setup

```bash
# Clone / open project folder
cd path/to/Tixo

# Install Flutter dependencies
flutter pub get

# iOS only — install CocoaPods
cd ios && pod install && cd ..

# Verify setup
flutter doctor
```

---

## 3. Running the App

```bash
# Run on connected device / simulator
flutter run

# Run in release mode (for performance testing)
flutter run --release
```

---

## 4. Building for Release

### Android (Google Play Store)

```bash
# Generate a signing keystore (first time only)
keytool -genkey -v -keystore tixo-release.jks \
  -alias tixo -keyalg RSA -keysize 2048 -validity 10000

# Build AAB (required for Play Store)
flutter build appbundle --release

# Output: build/app/outputs/bundle/release/app-release.aab
```

**android/key.properties** (create this file, add to .gitignore):
```
storePassword=YOUR_KEYSTORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=tixo
storeFile=path/to/tixo-release.jks
```

Update `android/app/build.gradle` to reference `key.properties` for signing.

### iOS (Apple App Store)

1. Open `ios/Runner.xcworkspace` in Xcode (not .xcodeproj)
2. Set your Apple Developer Team in Signing & Capabilities
3. Set Bundle Identifier: `com.tixo.app` (or your own)
4. Archive: **Product → Archive**
5. Distribute via Xcode Organizer → App Store Connect

---

## 5. App Store Requirements Checklist

### Google Play Store
- [x] targetSdkVersion set to latest (flutter.targetSdkVersion in build.gradle)
- [x] minSdkVersion 21 (covers ~99% of devices)
- [x] Portrait-only orientation declared in AndroidManifest
- [x] VIBRATE permission declared
- [ ] App signing configured with your keystore
- [ ] Privacy Policy URL added in Play Console
- [ ] App icon: 512×512 px PNG (no alpha) for store listing
- [ ] Feature graphic: 1024×500 px
- [ ] Screenshots for phone (min 2, max 8) — recommended: 1080×1920
- [ ] Content rating questionnaire completed in Play Console
- [ ] Store listing description (short ≤80 chars, full ≤4000 chars)

### Apple App Store
- [x] Info.plist: portrait orientation locked
- [x] iOS 13+ minimum deployment target
- [x] Privacy usage description included
- [ ] Bundle ID registered at developer.apple.com
- [ ] App icons: 1024×1024 (App Store), plus all required sizes via Xcode asset catalog
- [ ] Launch screen configured
- [ ] App Store Connect listing created
- [ ] Screenshots: 6.7" (iPhone 15 Pro Max) and 12.9" iPad (required)
- [ ] App Review notes (offline game, no in-app purchases)
- [ ] Privacy Policy URL (required since iOS 13)
- [ ] Age rating: 4+

---

## 6. App Icons

Generate all required icon sizes using a tool like:
- **Icon Kitchen**: https://icon.kitchen
- **App Icon Generator**: https://appicon.co

Upload a 1024×1024 master PNG (no rounded corners — iOS adds them automatically).

Place generated icons:
- Android: `android/app/src/main/res/mipmap-*/ic_launcher.png`
- iOS: `ios/Runner/Assets.xcassets/AppIcon.appiconset/`

---

## 7. Project Architecture

```
lib/
├── main.dart                     # Entry point, orientation lock
├── app.dart                      # MaterialApp + providers
├── constants/
│   ├── app_colors.dart           # Tixo design system colours
│   ├── app_theme.dart            # Material 3 theme
│   └── app_strings.dart          # All UI strings
├── models/
│   ├── game_config.dart          # GridSize, Difficulty, TimerOption enums + GameConfig
│   ├── game_state.dart           # Immutable board state, GameResult enum
│   └── tournament_state.dart     # Multi-round tournament state machine
├── services/
│   ├── game_logic.dart           # Win detection, heuristics (all grid sizes)
│   └── ai_service.dart           # Easy/Medium/Hard AI with Minimax + alpha-beta
├── providers/
│   ├── game_provider.dart        # Single game session: moves, timer, AI scheduling
│   └── tournament_provider.dart  # Tournament session: round management
├── widgets/
│   ├── tixo_button.dart          # Animated custom button
│   ├── cell_widget.dart          # Animated board cell (X/O/empty)
│   ├── game_board_widget.dart    # Responsive grid board
│   ├── timer_bar_widget.dart     # Progress bar + ring timer displays
│   ├── score_widget.dart         # P1 vs P2 score card
│   └── tournament_tracker_widget.dart  # Round dot track
└── screens/
    ├── splash_screen.dart        # Animated splash
    ├── home_screen.dart          # Main menu (Solo/Duel/Tournament)
    ├── game_config_screen.dart   # Grid/Timer/Difficulty/Rounds config
    ├── game_screen.dart          # Active gameplay
    ├── game_over_screen.dart     # Round result + next action
    ├── tournament_screen.dart    # Inter-round lobby
    └── tournament_results_screen.dart  # Final championship result
```

---

## 8. Key Design Decisions

| Decision | Rationale |
|----------|-----------|
| Provider (not Riverpod/Bloc) | Minimal boilerplate for a focused game |
| Minimax depth-limited by board size | 3x3 = full depth, 5x5 = depth 5, 7x7 = depth 3 to keep AI response < 1s |
| Win lengths: 3→3, 5→4, 7→5 | Standard scaling for strategic depth |
| Portrait-only | Optimal board layout on all phone sizes |
| Timer triggers game loss | Raises stakes; tiebreaker uses half the original timer |
| Immutable state objects | Predictable rebuilds, no accidental mutation |

---

## 9. Known Customisations You May Want

- **Sound effects**: Add `audioplayers` package, place `.mp3`/`.wav` files in `assets/sounds/`
- **Custom player names**: Pass player names through `GameConfig` and display on score widget
- **Leaderboard / stats**: Add `shared_preferences` persistence layer
- **Themes**: The colour system is isolated in `app_colors.dart` — swap to add dark mode

---

## 10. Privacy Policy

A privacy policy is **required** for both stores. Since Tixo is a fully offline game with no data collection, a minimal policy is sufficient. Recommended template: https://app-privacy-policy-generator.firebaseapp.com

Host it on any public URL and add it to both Play Console and App Store Connect.
