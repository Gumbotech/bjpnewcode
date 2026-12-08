# R8 ProGuard Configuration for com.postersforb.BB

-optimizationpasses 5
-dontusemixedcaseclassnames
-dontskipnonpubliclibraryclasses
-allowaccessmodification
-dontpreverify
-verbose
-optimizations !code/simplification/arithmetic,!code/simplification/cast,!field/*,!class/merging/*
-dontwarn **
-keepattributes Signature
-keepattributes *Annotation*

-assumenosideeffects class android.util.Log {
    public static boolean isLoggable(java.lang.String, int);
    public static int v(...);
    public static int i(...);
    public static int w(...);
    public static int d(...);
    public static int e(...);
}

# Preserve BB Android package
-keep class com.postersforb.BB.** { *; }

# Serialization & JNI
-keepclasseswithmembernames,includedescriptorclasses class * { native <methods>; }
-keepclasseswithmembernames class * { native <methods>; }
-keepclassmembers class * implements android.os.Parcelable { static ** CREATOR; }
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

# Flutter Embedding & Plugin Channels
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.plugins.GeneratedPluginRegistrant { *; }
-keep class * implements io.flutter.plugin.common.PluginRegistry$PluginRegistrantCallback { *; }
-keep class * implements io.flutter.embedding.engine.plugins.FlutterPlugin { *; }
-keep class dev.flutter.pigeon.** { *; }
-keep class * extends dev.flutter.pigeon.** { *; }
-keep class io.flutter.plugin.common.EventChannel { *; }
-keep class io.flutter.plugin.common.EventChannel$StreamHandler { *; }
-keep class io.flutter.plugin.common.EventChannel$EventSink { *; }
-keep class io.flutter.plugin.common.MethodChannel { *; }
-keep class io.flutter.plugin.common.MethodChannel$MethodCallHandler { *; }
-keep class io.flutter.plugin.common.MethodChannel$Result { *; }
-keep class io.flutter.plugin.common.BinaryMessenger { *; }
-keep class io.flutter.plugins.videoplayer.** { *; }
-keep class io.flutter.plugins.sharedpreferences.** { *; }
-keep class androidx.sharedpreferences.** { *; }
-keep class com.dexterous.flutterlocalnotifications.** { *; }

# Active SDKs (Firebase, Facebook, PhonePe, Razorpay, Play Core, uCrop)
-keep class com.google.firebase.** { *; }
-keep class com.firebase.** { *; }
-keep class com.facebook.** { *; }
-keepclassmembers class com.facebook.** { *; }
-keep class dev.hassanansari.phone_pe_pg.** { *; }
-keepclassmembers class dev.hassanansari.phone_pe_pg.** { *; }
-keep class com.phonepe.** { *; }
-keepclassmembers class com.phonepe.** { *; }
-keep class com.razorpay.** { *; }
-keepclassmembers class com.razorpay.** { *; }
-keep class com.google.android.apps.nbu.paisa.inapp.client.api.** { *; }
-keep class com.google.android.play.core.** { *; }
-keep class com.yalantis.ucrop.** { *; }

# Gson, OkHttp & Kotlin
-dontwarn sun.misc.**
-keep class com.google.gson.* { *; }
-keep class * extends com.google.gson.TypeAdapter
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer
-keepclassmembers,allowobfuscation class * {
  @com.google.gson.annotations.SerializedName <fields>;
}
-keep,allowobfuscation,allowshrinking class com.google.gson.reflect.TypeToken
-keep,allowobfuscation,allowshrinking class * extends com.google.gson.reflect.TypeToken
-dontwarn org.bouncycastle.**
-dontwarn org.conscrypt.**
-dontwarn org.openjsse.**
-dontwarn kotlin.**
-keep class kotlin.** { *; }
-keep class kotlin.Metadata { *; }
-dontwarn kotlin.Unit
-dontwarn kotlin.jvm.internal.**

# FFmpegKit
-keep class com.antonkarpenko.ffmpegkit.** { *; }
-keep interface com.antonkarpenko.ffmpegkit.** { *; }
-keepclassmembers class com.antonkarpenko.ffmpegkit.** { *; }
-keepclasseswithmembernames class com.antonkarpenko.ffmpegkit.** { native <methods>; }
-keep class com.antonkarpenko.ffmpegkit.AbiDetect { *; }
-keepclassmembers class com.antonkarpenko.ffmpegkit.AbiDetect { *; }
-keepclasseswithmembernames class com.antonkarpenko.ffmpegkit.AbiDetect { native <methods>; }
-keep class com.antonkarpenko.ffmpegkit.FFmpegKitConfig { *; }
-keepclassmembers class com.antonkarpenko.ffmpegkit.FFmpegKitConfig { *; }
-keepclasseswithmembernames class com.antonkarpenko.ffmpegkit.FFmpegKitConfig { native <methods>; }
-keep class com.antonkarpenko.ffmpegkit.FFmpegKitFlutterPlugin { *; }
-keepclassmembers class com.antonkarpenko.ffmpegkit.FFmpegKitFlutterPlugin { *; }
