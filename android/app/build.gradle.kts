import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// ==============================================================================
// KEYSTORE PROPERTIES LOADING
// ==============================================================================
// Load keystore properties from key.properties file (for both local and CI builds)
// The key.properties file should contain:
//   storePassword=<password>
//   keyPassword=<password>
//   keyAlias=<alias>
//   storeFile=<filename>  (relative to android/app/ directory)
// ==============================================================================

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.bilallisparepart.bilalli"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.bilallisparepart.bilalli"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // ==============================================================================
    // SIGNING CONFIGURATIONS
    // ==============================================================================
    signingConfigs {
        create("release") {
            // Only configure if key.properties exists (CI or local with keystore)
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String?
                keyPassword = keystoreProperties["keyPassword"] as String?
                storeFile = keystoreProperties["storeFile"]?.let { file(it as String) }
                storePassword = keystoreProperties["storePassword"] as String?
            }
        }
    }

    buildTypes {
        release {
            // ==============================================================================
            // RELEASE BUILD CONFIGURATION
            // ==============================================================================
            // Use release signing config if key.properties exists, otherwise fail
            // This ensures we NEVER accidentally build with debug signing in release mode
            // ==============================================================================
            
            if (keystorePropertiesFile.exists()) {
                signingConfig = signingConfigs.getByName("release")
            } else {
                // If no key.properties, the build will fail during signing
                // This is intentional to prevent unsigned release builds
                signingConfig = null
            }

            // Enable code shrinking, obfuscation, and optimization with R8
            isMinifyEnabled = true
            isShrinkResources = true
            
            // ProGuard rules file for handling missing Play Core classes
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
        
        debug {
            // Debug builds use debug signing (default)
            signingConfig = signingConfigs.getByName("debug")
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

flutter {
    source = "../.."
}
