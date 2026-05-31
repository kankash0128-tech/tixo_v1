# Tixo — App Store & Google Play Compliance Checklist

**App:** Tixo — Tic-Tac-Toe for Kids & Adults
**Platforms:** Apple App Store · Google Play Store
**Last reviewed:** April 2026

---

## 1. Privacy & Data Collection

### Both Platforms
- [ ] **Privacy Policy URL** — Host a publicly accessible, plain-language privacy policy and link it in both store listings.
- [ ] **No unnecessary data collection** — Tixo is a local game with no accounts; confirm no analytics SDK collects PII without disclosure.
- [ ] **Data minimisation** — Only collect what is strictly required (e.g., crash logs if using Firebase Crashlytics).
- [ ] **Third-party SDKs** — Audit every SDK (analytics, ads, fonts) for their own data practices and disclose them in your privacy policy.

### Apple App Store (App Privacy "Nutrition Label")
- [ ] Complete the **App Privacy questionnaire** in App Store Connect — data types collected, purposes, and whether data is linked to identity.
- [ ] If using no tracking/analytics: select **"Data Not Collected"** — the simplest and safest option for a local game.
- [ ] Add **NSUserTrackingUsageDescription** to `Info.plist` only if you implement ATT tracking (avoid for this app).

### Google Play (Data Safety Section)
- [ ] Complete the **Data Safety form** in Play Console — declare what data is collected, whether it is shared with third parties, and whether it is encrypted in transit.
- [ ] If using no analytics/ads: declare **no data collected** — straightforward for a local-only game.
- [ ] Ensure your privacy policy URL is entered under **Store Listing → Privacy Policy**.

---

## 2. Children & COPPA / COPPA-Adjacent Rules

Tixo is marketed to kids and adults. This triggers the strictest compliance tier.

### COPPA (USA — Children's Online Privacy Protection Act)
- [ ] **Do not collect any personal information from users under 13** — no name, email, device ID, location, or persistent identifiers.
- [ ] **No behavioural advertising** to children (even indirectly through an ad SDK).
- [ ] **No third-party analytics that fingerprint users** — e.g., Amplitude, Mixpanel — unless you have a COPPA-compliant configuration.
- [ ] If you add ads: use only **child-directed ad networks** with COPPA mode enabled (e.g., Google AdMob `tagForChildDirectedTreatment(true)`).

### GDPR (EU — General Data Protection Regulation)
- [ ] **No processing of personal data** without a lawful basis (consent, legitimate interest, etc.).
- [ ] For users under 16 in the EU, parental consent is required before any data processing.
- [ ] Provide a way for users to **request deletion of their data** (even if it's just crash logs — document the process).
- [ ] If using analytics: ensure data is stored within GDPR-compliant regions or a standard contractual clause is in place with the vendor.

### Apple — Kids Category
- [ ] If you place the app in the **Kids category** on the App Store, Apple requires:
  - No advertising (including cross-promotion of other apps) without parental gate.
  - No links to the internet or social media without parental gate.
  - No in-app purchases without parental gate.
  - No data collection or sharing (Apple enforces this strictly — no third-party analytics allowed).
- [ ] **Parental gate** must be implemented before any outbound link, purchase, or external content.

### Google Play — Families Policy
- [ ] Apps targeting children (or mixed audiences) must comply with the **Families Policy**.
- [ ] Ads must come from a **Google Play-certified ad network** with child-appropriate content controls.
- [ ] **No data collection APIs** that are not approved for child-directed use.
- [ ] Mark the app as **"Designed for Families"** in Play Console if you want it featured in the Family section.
- [ ] Comply with **Teacher Approved** program requirements if targeting educational use.

---

## 3. Permissions

### Android
- [ ] Only request permissions that are **strictly necessary** — Tixo requires none for core gameplay.
- [ ] Do not request `READ_CONTACTS`, `ACCESS_FINE_LOCATION`, `READ_CALL_LOG`, or any sensitive permission without a clear user-facing justification.
- [ ] If vibration feedback is added: `VIBRATE` is a normal (auto-granted) permission — acceptable.
- [ ] Declare all permissions in `AndroidManifest.xml`; Google reviews undeclared permission usage.

### iOS
- [ ] Add usage description strings to `Info.plist` for every permission your app requests (camera, microphone, etc.) — Tixo requires none.
- [ ] Do **not** use private/restricted APIs (Apple rejects apps that call undocumented APIs even if they don't use them).

---

## 4. Content & Age Rating

### Apple App Store
- [ ] Set the correct **age rating** via the questionnaire in App Store Connect. Tixo with no violence, no adult content, no user-generated content → **4+**.
- [ ] No content that Apple classifies as objectionable — no hate speech, sexual content, graphic violence, or real-money gambling.
- [ ] Game must be **complete and fully functional** at submission — no placeholder screens or "coming soon" features.
- [ ] **Metadata must match app functionality** — screenshots, description, and keywords must accurately reflect the game.

### Google Play
- [ ] Complete the **content rating questionnaire** (IARC system) — Tixo qualifies for **Everyone (E)** or **PEGI 3**.
- [ ] No content that violates Google's **Inappropriate Content Policy** — no graphic violence, sexual content, hate, bullying.
- [ ] App must not crash or exhibit significant bugs on the target device set — Google tests on real devices before approval.

---

## 5. Technical & Platform Requirements

### Android
- [ ] **Target API level** — Must target at least **Android 14 (API 34)** as of August 2024 (Google raises this annually).
- [ ] **64-bit support** — Flutter produces 64-bit binaries by default; confirm `abiFilters` includes `arm64-v8a` and `x86_64`.
- [ ] **App signing** — Use Google Play App Signing (mandatory for new apps); upload a signing key in Play Console.
- [ ] **Adaptive icons** — Provide `mipmap-anydpi-v26/ic_launcher.xml` with foreground/background layers (or current PNG icons as minimum).
- [ ] **Permissions review** — Google Play will flag over-privileged apps during review.
- [ ] **App Bundle (AAB)** — Submit as an `.aab` file (not APK); required for new apps since August 2021.

### iOS
- [ ] **Minimum iOS version** — Declare a minimum that covers ≥ 90% of devices; iOS 16+ recommended for 2026 submissions.
- [ ] **App Transport Security (ATS)** — All network calls must use HTTPS. If no network calls: ATS is trivially satisfied.
- [ ] **Launch screen** — Must have a `LaunchScreen.storyboard` (not a static image); Flutter provides one by default.
- [ ] **IPv6 support** — Apple tests on IPv6-only networks; Flutter apps are compliant by default.
- [ ] **No private API usage** — Apple scans binaries; any call to private API = instant rejection.
- [ ] **Bitcode** — Deprecated as of Xcode 14; leave disabled.
- [ ] **Screen sizes** — App must scale correctly on all current iPhone and iPad screen sizes.

---

## 6. Store Listing Requirements

### Both Platforms
- [ ] **App name** — "Tixo" — check for trademark conflicts before submission.
- [ ] **Short description** — Accurate, no misleading claims, no competitor names.
- [ ] **Screenshots** — Must be actual in-game screenshots (no mock-ups that misrepresent gameplay).
- [ ] **Icon** — Must not copy or imitate another app's icon; no Apple/Google logos.
- [ ] **Category** — Games → Puzzle or Board Game.

### Apple App Store Connect
- [ ] **Promotional text** — Up to 170 characters; appears above the description and can be updated without a new submission.
- [ ] **Keywords** — 100 characters max; no competitor names, no keyword stuffing.
- [ ] **Review notes** — Include instructions for the reviewer if any feature is not obvious.
- [ ] **Demo account** — Not needed for Tixo (no login), but note this in the review notes.

### Google Play Console
- [ ] **Short description** — 80 characters max.
- [ ] **Full description** — 4,000 characters max; no spam phrases.
- [ ] **Feature graphic** — 1024 × 500 px banner (required for featuring).
- [ ] **Phone screenshots** — Minimum 2, maximum 8 per device type.

---

## 7. Monetization Compliance

### In-App Purchases (if added in future)
- [ ] **Apple** — All digital goods and subscriptions must go through **Apple's In-App Purchase system** (30% / 15% fee). No linking to external payment pages.
- [ ] **Google** — All in-app digital purchases must use **Google Play Billing** (15%–30% fee). External billing is allowed in certain regions under the User Choice Billing program.
- [ ] Clearly disclose the cost before purchase; no dark patterns.
- [ ] **Restore purchases** button required for iOS non-consumable and subscription IAPs.
- [ ] Subscription terms must be **clearly disclosed** before the user subscribes (duration, price, auto-renewal, cancellation).

### Advertising (if added)
- [ ] Use only **child-safe ad networks** given the kids audience — Google AdMob with child-directed settings, or similar.
- [ ] Ads must not **mimic game content** or deceive users into clicking them.
- [ ] Ads must not appear on **loading screens** where a user might tap accidentally.
- [ ] **Apple** — Ads must be clearly labelled as ads; no pop-ups that cover the full screen on first launch.
- [ ] **Google** — Must comply with the [Google Play Ad Policy](https://support.google.com/googleplay/android-developer/answer/9857753).

### Premium / Paid App
- [ ] If charging upfront: no major features hidden behind further IAPs without disclosure.
- [ ] **Apple** — No free trial via a paid app (use subscription with free trial instead).

---

## 8. Accessibility

- [ ] **Dynamic Type (iOS)** — Text should scale with system font size settings.
- [ ] **Large Text (Android)** — UI should not break when font scale is increased.
- [ ] **Screen reader support** — Add semantic labels to game cells and buttons (Flutter `Semantics` widget).
- [ ] **Colour contrast** — WCAG AA requires 4.5:1 contrast ratio for text. Check coral (#FF6B35) text on cream (#FFF9ED) background.
- [ ] **Touch target size** — Minimum 44×44 pt (iOS) / 48×48 dp (Android) for all interactive elements.

---

## 9. Pre-Submission Checklist

- [ ] Run `flutter analyze` — no errors or warnings.
- [ ] Test on **physical device** (both iOS and Android) before submission.
- [ ] Test **offline** — Tixo is a local game; it must work with no internet connection.
- [ ] Test on **oldest supported OS version** you declared.
- [ ] Test **all grid sizes** (3×3, 5×5, 7×7) and all game modes (Solo, Duel, Tournament).
- [ ] Test **tournament complete flow** end-to-end.
- [ ] Verify **app does not crash** on fresh install (no cached state assumptions).
- [ ] **Android** — Build a release AAB: `flutter build appbundle --release`
- [ ] **iOS** — Archive and validate in Xcode before uploading to App Store Connect.
- [ ] Check **ProGuard / R8** rules haven't stripped required Flutter classes (release build test).

---

## 10. Key Contacts & Resources

| Resource | Link |
|---|---|
| Apple App Store Review Guidelines | https://developer.apple.com/app-store/review/guidelines/ |
| Google Play Developer Policy | https://play.google.com/about/developer-content-policy/ |
| Apple App Privacy Details | https://developer.apple.com/app-store/app-privacy-details/ |
| Google Play Data Safety | https://support.google.com/googleplay/android-developer/answer/10787469 |
| COPPA Compliance (FTC) | https://www.ftc.gov/legal-library/browse/rules/childrens-online-privacy-protection-rule-coppa |
| GDPR — ICO Guide | https://ico.org.uk/for-organisations/guide-to-data-protection/guide-to-the-general-data-protection-regulation-gdpr/ |
| Google Families Policy | https://play.google.com/about/families/ |
| Apple Kids Category Guidelines | https://developer.apple.com/app-store/review/guidelines/#kids |

---

*This checklist reflects platform requirements as of April 2026. Both Apple and Google update their policies regularly — re-verify before each major submission.*
