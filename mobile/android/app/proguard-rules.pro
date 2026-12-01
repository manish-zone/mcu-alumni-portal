# Keep Flutter Google Sign-In, Credential Manager, Google Identity SDK, and App classes intact under R8
-keep class in.ac.mcu.alumni.mcu_alumni_app.** { *; }
-keep class io.flutter.plugins.googlesignin.** { *; }
-keep class com.google.android.libraries.identity.googleid.** { *; }
-keep class androidx.credentials.** { *; }
-keep class com.google.android.gms.auth.** { *; }
-keep class com.google.android.gms.common.** { *; }
-dontwarn okhttp3.**
-dontwarn okio.**
