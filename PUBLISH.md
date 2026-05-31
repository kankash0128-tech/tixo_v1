# Tixo — Publishing Guide

## Quick steps before publishing

---

## Android — Google Play Store

### Step 1: Generate your release keystore (once only)

Run this from your terminal (anywhere):

```bash
keytool -genkey -v \
  -keystore ~/tixo-release-key.jks \
  -keyalg RSA -keysize 2048 \
  -validity 10000 \
  -alias tixo
```

Keep this file **safe forever** — you cannot update your app on Play Store without it.

### Step 2: Create `android/key.properties`

Create the file `android/key.properties` in your project (never commit this to git):

```
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=tixo
storeFile=/Users/YOUR_NAME/tixo-release-key.jks
```

Add to `.gitignore`:
```
android/key.properties
android/app/key.jks
*.jks
```

### Step 3: Build the release App Bundle

```bash
cd ~/Documents/Claude/Projects/Tixo
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

### Step 4: Google Play Console

1. Go to [play.google.com/console](https://play.google.com/console)
2. Create app → set up store listing
3. Upload the `.aab` under **Release → Production → Create new release**
4. Fill in:
   - App name: **Tixo**
   - Short description: `Fast, fun Tic-Tac-Toe — Solo, Duel and Tournament modes`
   - Full description: see below
   - Category: **Games → Puzzle**
   - Content rating: complete IARC questionnaire → targets **Everyone**
   - Data Safety: select **No personal data collected** (Google Mobile Ads collects anonymised advertising IDs, but Tixo itself collects no user data).
   - Privacy Policy URL: add your hosted policy URL

### Store listing copy

**Short description (80 chars max)**
```
Fun, premium Tic-Tac-Toe — Play solo, duel a friend, or compete in tournaments!
```

**Full description**
```
Tixo is the ultimate Tic-Tac-Toe experience for kids and adults!

🎮 THREE GAME MODES
• Solo Play — take on a smart AI at Easy, Medium, or Hard difficulty
• Duel Mode — two players on one device
• Tournament — play a competitive series of rounds and crown a champion (Premium Unlock)

🏆 TOURNAMENT FEATURES
• Choose 3, 5, or 7-round tournaments
• Automatic tiebreaker round with a reduced timer if scores are tied

⏱ TIMED GAMES
• Choose 10s, 15s, 20s time limits per move — or play at your own pace
• Run out of time and you lose the round!

🎯 THREE GRID SIZES
• 3×3 classic — first to 3 in a row wins (Free forever!)
• 5×5 — need 4 in a row (Premium Unlock)
• 7×7 — need 5 in a row (Premium Unlock)

🎨 BEAUTIFUL DESIGN & CUSTOM SOUNDS
• Gorgeous custom design with premium color schemes and bubbly glassmorphism.
• Delightful custom sound effects and haptic feedback.
• Quick sound toggle directly on the home screen.

👑 GO PREMIUM
Tixo is free to play with the 3×3 grid. Upgrade to Premium to:
• Unlock larger grid sizes (5×5 and 7×7) for ultimate challenge
• Unlock competitive Tournament Mode
• Remove all advertisements completely!

Alternatively, you can choose to purchase the "Remove Ads" option separately.

Fully offline-compatible. No account registration required.
```

---

## iOS — Apple App Store

### Step 1: Set the Bundle ID in Xcode

1. Open: `ios/Runner.xcworkspace` in Xcode
2. Select **Runner** target → **General**
3. Set **Bundle Identifier** to `com.tixo.app` (or your own reverse-domain, e.g. `com.yourname.tixo`)
4. Set **Version** to `1.0` and **Build** to `1`
5. Set **Deployment Target** to `14.0`

### Step 2: Set up signing

1. In Xcode → **Runner** → **Signing & Capabilities**
2. Sign in with your Apple Developer account
3. Select your **Team**
4. Xcode will auto-manage provisioning profiles

### Step 3: Archive and upload

```bash
# From terminal (or use Xcode Product → Archive):
cd ~/Documents/Claude/Projects/Tixo
flutter build ipa --release
```

Or in Xcode:
1. Select **Any iOS Device** as the build target
2. **Product → Archive**
3. In Organizer → **Distribute App → App Store Connect**
4. Follow the wizard to upload

### Step 4: App Store Connect

1. Go to [appstoreconnect.apple.com](https://appstoreconnect.apple.com)
2. Create a new app — use the Bundle ID you set in Xcode
3. Fill in:
   - **Name**: Tixo
   - **Subtitle**: Tic-Tac-Toe for Kids & Adults
   - **Category**: Games → Puzzle
   - **Age Rating**: 4+
   - **Privacy**: select "No Data Collected"
   - **App Privacy URL**: add your hosted privacy policy
4. Upload screenshots (minimum 2 per device type)
5. Select the build you uploaded → Submit for Review

---

## Screenshots needed

| Device | Size |
|---|---|
| iPhone 6.9" (Pro Max) | 1320 × 2868 px |
| iPhone 6.5" (Plus) | 1284 × 2778 px |
| iPad 13" | 2064 × 2752 px |
| Android phone | 1080 × 1920 px minimum |
| Android 7-inch tablet | 1200 × 1920 px |
| Android 10-inch tablet | 1920 × 1200 px |

To take screenshots from the simulator:
```bash
# Android — while simulator is open
flutter screenshot

# iOS — use Xcode Simulator → File → Save Screenshot
```

---

## Privacy Policy

You must host a privacy policy before submitting to either store.
Since Tixo collects no data, you can use this minimal template:

```
Tixo Privacy Policy
Last updated: April 2026

Tixo does not collect, store, or share any personal data.
The app works fully offline. No analytics, advertising,
or third-party SDKs are included.

Contact: your@email.com
```

Host it on GitHub Pages, Notion, or any public URL.

---

## Version bump for future updates

Edit `pubspec.yaml`:
```yaml
version: 1.1.0+2   # format: semver+build-number
```

The build number must increase with every Play Store / App Store upload.
