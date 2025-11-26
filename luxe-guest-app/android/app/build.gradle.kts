plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.esdc.luxe_guest_app"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
    // Unique Application ID for Luxe Hotel Guest App
    applicationId = "com.esdc.luxe_guest_app"
    // Minimum SDK: Android 5.0 (Lollipop) - covers 99%+ devices
    minSdkVersion(flutter.minSdkVersion)
    // Target SDK: Android 14 (latest stable)
    targetSdk = 34
    versionCode = 1
    versionName = "0.1.0"
        
    // Multi-dex support for apps with 65K+ methods
    multiDexEnabled = true
    }

    buildTypes {
        release {
            // Optimizations for release build
            isMinifyEnabled = false  // Disable minify to avoid ProGuard issues
            isShrinkResources = false
            // Using debug signing for now - replace with your own keystore in production
            signingConfig = signingConfigs.getByName("debug")
        }
        debug {
            isDebuggable = true
            applicationIdSuffix = ".debug"
            versionNameSuffix = "-debug"
        }
    }
}

flutter {
    source = "../.."
}
