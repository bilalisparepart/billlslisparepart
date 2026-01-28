# ==============================================================================
# PROGUARD RULES FOR BILALLI SPARE PART MANAGER
# ==============================================================================
# This file contains ProGuard/R8 rules to handle missing Google Play Core
# classes that Flutter may reference for deferred components (dynamic feature
# modules). Since this app does not use deferred components, we suppress
# warnings for these missing classes.
# ==============================================================================

# ==============================================================================
# GOOGLE PLAY CORE - DEFERRED COMPONENTS
# ==============================================================================
# Flutter's Android build may reference Play Core classes for deferred 
# components. If not using this feature, R8 will fail during release build.
# These -dontwarn rules tell R8 to ignore the missing classes safely.

-dontwarn com.google.android.play.core.splitcompat.SplitCompatApplication
-dontwarn com.google.android.play.core.splitinstall.SplitInstallException
-dontwarn com.google.android.play.core.splitinstall.SplitInstallManager
-dontwarn com.google.android.play.core.splitinstall.SplitInstallManagerFactory
-dontwarn com.google.android.play.core.splitinstall.SplitInstallRequest
-dontwarn com.google.android.play.core.splitinstall.SplitInstallRequest$Builder
-dontwarn com.google.android.play.core.splitinstall.SplitInstallSessionState
-dontwarn com.google.android.play.core.splitinstall.SplitInstallStateUpdatedListener
-dontwarn com.google.android.play.core.tasks.OnFailureListener
-dontwarn com.google.android.play.core.tasks.OnSuccessListener
-dontwarn com.google.android.play.core.tasks.Task

# ==============================================================================
# GOOGLE PLAY CORE - APP UPDATE
# ==============================================================================
# Additional Play Core classes that may be referenced

-dontwarn com.google.android.play.core.appupdate.AppUpdateInfo
-dontwarn com.google.android.play.core.appupdate.AppUpdateManager
-dontwarn com.google.android.play.core.appupdate.AppUpdateManagerFactory
-dontwarn com.google.android.play.core.install.InstallState
-dontwarn com.google.android.play.core.install.InstallStateUpdatedListener
-dontwarn com.google.android.play.core.install.model.AppUpdateType
-dontwarn com.google.android.play.core.install.model.InstallStatus
-dontwarn com.google.android.play.core.install.model.UpdateAvailability

# ==============================================================================
# GOOGLE PLAY CORE - REVIEW
# ==============================================================================
# In-app review API classes

-dontwarn com.google.android.play.core.review.ReviewInfo
-dontwarn com.google.android.play.core.review.ReviewManager
-dontwarn com.google.android.play.core.review.ReviewManagerFactory

# ==============================================================================
# GOOGLE PLAY CORE - ASSET DELIVERY
# ==============================================================================
# Asset pack delivery classes

-dontwarn com.google.android.play.core.assetpacks.AssetPackManager
-dontwarn com.google.android.play.core.assetpacks.AssetPackManagerFactory
-dontwarn com.google.android.play.core.assetpacks.AssetPackState
-dontwarn com.google.android.play.core.assetpacks.AssetPackStateUpdateListener

# ==============================================================================
# FLUTTER-SPECIFIC RULES
# ==============================================================================
# Keep Flutter engine classes

-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# ==============================================================================
# HIVE DATABASE RULES
# ==============================================================================
# Keep Hive model classes (used in this app)

-keep class * extends com.hive.** { *; }
-keepclassmembers class * {
    @com.hive.** *;
}

# ==============================================================================
# GENERAL ANDROID RULES
# ==============================================================================
# Keep native methods

-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep Parcelable implementations
-keepclassmembers class * implements android.os.Parcelable {
    static ** CREATOR;
}

# Keep Serializable implementations
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

# ==============================================================================
# OPTIMIZATION SETTINGS
# ==============================================================================
# Don't obfuscate for easier debugging of crash reports
# Comment out the line below if you want full obfuscation
# -dontobfuscate

# Keep line numbers for stack traces
-keepattributes SourceFile,LineNumberTable

# If keeping line numbers, hide the original source file name
-renamesourcefileattribute SourceFile

# ==============================================================================
# END OF PROGUARD RULES
# ==============================================================================
