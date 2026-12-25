# SpotWFC MVP — R8 / ProGuard keep rules for Android release builds

# Flutter wrapper & embedding
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep Google Play Services Location classes used by geolocator
-keep class com.google.android.gms.location.** { *; }
-keep class com.baseflow.geolocator.** { *; }

# Suppress harmless warnings from optional third-party references
-dontwarn okhttp3.**
-dontwarn okio.**
-dontwarn org.conscrypt.**
-dontwarn com.google.android.gms.**
