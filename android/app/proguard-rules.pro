# Keep Google Play Billing & SQLite/Drift classes referenced via reflection/JNI.
-keep class com.android.billingclient.api.** { *; }
-keep class androidx.security.crypto.** { *; }
-dontwarn com.google.errorprone.annotations.**
