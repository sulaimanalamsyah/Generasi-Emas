# ENI Care R8 / ProGuard keep rules

# Flutter Engine & Plugins
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class com.enicare.app.** { *; }

# Keep annotations & generic signatures required by Firebase / Gson / WebView bridges
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod
-dontwarn com.google.errorprone.annotations.**
-dontwarn javax.annotation.**
-dontwarn org.codehaus.mojo.animal_sniffer.**

# Flutter deferred components reference Play Core only when deferred modules are used
-dontwarn com.google.android.play.core.**

