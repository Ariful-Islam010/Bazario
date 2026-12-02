# Flutter ProGuard / R8 Rules for Production Obfuscation & Shrinking

# Flutter Engine & Plugins
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Flutter Secure Storage & Crypto Keystore
-keep class androidx.security.crypto.** { *; }

# Preserve line numbers and annotations for debugging crash stacktraces
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes InnerClasses
-keepattributes SourceFile,LineNumberTable

# Suppress warnings from common libraries
-dontwarn io.flutter.**
-dontwarn androidx.security.crypto.**
