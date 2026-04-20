# ProGuard rules for app hardening
# Keep Flutter engine entry points and reflection used by Flutter
-keep class io.flutter.app.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }

# Keep generated plugin registrant
-keep class com.**.GeneratedPluginRegistrant { *; }

# Remove logging implementations (optional - keep if you need runtime logs)
-assumenosideeffects class android.util.Log {
    public static int v(...);
    public static int i(...);
    public static int d(...);
    public static int w(...);
    public static int e(...);
}

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep annotation runtime
-keepattributes *Annotation*

# Add any app-specific keep rules below
