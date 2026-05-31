# Flutter specific rules
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Google Fonts
-keep class com.google.** { *; }

# Provider
-keep class androidx.lifecycle.** { *; }

# Keep app classes
-keep class com.tixo.app.** { *; }

# ── Google Play Billing (in_app_purchase) ─────────────────────────────────────
-keep class com.android.billingclient.** { *; }
-keep class com.android.vending.billing.** { *; }
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes EnclosingMethod

# ── Google Mobile Ads (AdMob) ─────────────────────────────────────────────────
-keep class com.google.android.gms.ads.** { *; }
-keep class com.google.ads.** { *; }
-dontwarn com.google.android.gms.ads.**

# ── audioplayers ──────────────────────────────────────────────────────────────
-keep class xyz.luan.audioplayers.** { *; }

# ── Shared Preferences ───────────────────────────────────────────────────────
-keep class androidx.preference.** { *; }
