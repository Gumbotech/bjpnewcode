## ============================================
## PRODUCTION OPTIMIZATION RULES
## ============================================

# Optimization
-optimizationpasses 5
-dontusemixedcaseclassnames
-dontskipnonpubliclibraryclasses
-allowaccessmodification
-dontpreverify
-verbose

# Remove debug logging in release builds
-assumenosideeffects class android.util.Log {
    public static boolean isLoggable(java.lang.String, int);
    public static int v(...);
    public static int i(...);
    public static int w(...);
    public static int d(...);
    public static int e(...);
}

# Remove unused code selectively
-optimizations !code/simplification/arithmetic,!code/simplification/cast,!field/*,!class/merging/*

# Remove warnings
-dontwarn **

# Keep attributes for Gson
-keepattributes Signature
-keepattributes *Annotation*

## ============================================
## FLUTTER
## ============================================
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Flutter Plugin Registrant
-keep class io.flutter.plugins.GeneratedPluginRegistrant { *; }
-keep class * implements io.flutter.plugin.common.PluginRegistry$PluginRegistrantCallback { *; }
-keep class * implements io.flutter.embedding.engine.plugins.FlutterPlugin { *; }

# Flutter Pigeon
-keep class dev.flutter.pigeon.** { *; }
-keep class * extends dev.flutter.pigeon.** { *; }

# EventChannel / MethodChannel for plugins
-keep class io.flutter.plugin.common.EventChannel { *; }
-keep class io.flutter.plugin.common.EventChannel$StreamHandler { *; }
-keep class io.flutter.plugin.common.EventChannel$EventSink { *; }
-keep class io.flutter.plugin.common.MethodChannel { *; }
-keep class io.flutter.plugin.common.MethodChannel$MethodCallHandler { *; }
-keep class io.flutter.plugin.common.MethodChannel$Result { *; }
-keep class io.flutter.plugin.common.BinaryMessenger { *; }

# Video Player plugin
-keep class io.flutter.plugins.videoplayer.** { *; }

# Shared Preferences
-keep class io.flutter.plugins.sharedpreferences.** { *; }
-keep class androidx.sharedpreferences.** { *; }

## ============================================
## THIRD PARTY LIBRARIES
## ============================================

# Cashfree
-keep class com.cashfree.pg.** { *; }
-keep class com.cashfree.pg.analytics.** { *; }

# PhonePe
-keep class dev.hassanansari.phone_pe_pg.** { *; }
-keepclassmembers class dev.hassanansari.phone_pe_pg.** { *; }
-keep class com.phonepe.** { *; }
-keepclassmembers class com.phonepe.** { *; }

# Firebase
-keep class com.google.firebase.** { *; }
-keep class com.firebase.** { *; }

# Razorpay
-keep class com.razorpay.** { *; }
-keepclassmembers class com.razorpay.** { *; }

# Facebook
-keep class com.facebook.** { *; }
-keepclassmembers class com.facebook.** { *; }

# Amplitude
-keep class com.amplitude.** { *; }

# Image Cropper
-keep class com.yalantis.ucrop.** { *; }

# Google Play Core
-keep class com.google.android.play.core.** { *; }
-keep class com.google.android.apps.nbu.paisa.inapp.client.api.** { *; }

# Gson rules
-dontwarn sun.misc.**
-keep class * extends com.google.gson.TypeAdapter
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer
-keepclassmembers,allowobfuscation class * {
  @com.google.gson.annotations.SerializedName <fields>;
}
-keep,allowobfuscation,allowshrinking class com.google.gson.reflect.TypeToken
-keep,allowobfuscation,allowshrinking class * extends com.google.gson.reflect.TypeToken

# OkHttp optional dependencies
-dontwarn org.bouncycastle.**
-dontwarn org.conscrypt.**
-dontwarn org.openjsse.**

# Kotlin
-dontwarn kotlin.**
-keep class kotlin.** { *; }
-keep class kotlin.Metadata { *; }
-dontwarn kotlin.Unit
-dontwarn kotlin.jvm.internal.**

## ============================================
## FFmpeg Kit
## ============================================

# Core FFmpeg Kit
-keep class com.antonkarpenko.ffmpegkit.** { *; }
-keep interface com.antonkarpenko.ffmpegkit.** { *; }
-keepclassmembers class com.antonkarpenko.ffmpegkit.** { *; }
-keepclasseswithmembernames class com.antonkarpenko.ffmpegkit.** { native <methods>; }

# AbiDetect (critical for native library loading)
-keep class com.antonkarpenko.ffmpegkit.AbiDetect { *; }
-keepclassmembers class com.antonkarpenko.ffmpegkit.AbiDetect { *; }
-keepclasseswithmembernames class com.antonkarpenko.ffmpegkit.AbiDetect { native <methods>; }

# FFmpegKitConfig (critical for initialization)
-keep class com.antonkarpenko.ffmpegkit.FFmpegKitConfig { *; }
-keepclassmembers class com.antonkarpenko.ffmpegkit.FFmpegKitConfig { *; }
-keepclasseswithmembernames class com.antonkarpenko.ffmpegkit.FFmpegKitConfig { native <methods>; }

# Flutter Plugin
-keep class com.antonkarpenko.ffmpegkit.FFmpegKitFlutterPlugin { *; }
-keepclassmembers class com.antonkarpenko.ffmpegkit.FFmpegKitFlutterPlugin { *; }

# Native methods (general)
-keepclasseswithmembernames,includedescriptorclasses class * { native <methods>; }

# Prevent plugin stripping
-keep class * implements io.flutter.embedding.engine.plugins.FlutterPlugin { *; }

## ============================================
## NATIVE AND SERIALIZATION
## ============================================

# Native methods
-keepclasseswithmembernames class * { native <methods>; }

# Parcelable
-keepclassmembers class * implements android.os.Parcelable { static ** CREATOR; }

# Serializable
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    !static !transient <fields>;
    !private <fields>;
    !private <methods>;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

## ============================================
## OTHER PLUGINS
## ============================================

-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keep class com.google.gson.* { *; }
