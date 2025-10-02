plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.gerayehealthcare.mobile"
    compileSdk = 36  // Required by Flutter plugins (backward compatible)
    ndkVersion = "27.0.12077973"  // Explicitly set NDK version

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.gerayehealthcare.mobile"
        minSdk = flutter.minSdkVersion  // Minimum supported: Android 5.0 (Lollipop)
        targetSdk = 35  // Target stable API 35
        versionCode = 1  // From pubspec.yaml: version: 1.0.0+1
        versionName = "1.0.0"
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
