plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.gerayehealthcare.mobile"
    compileSdk = 36  // Required by Flutter plugins (backward compatible)
    ndkVersion = "27.0.12077973"

    compileOptions {
        // Use Java 17 to match modern AGP/Flutter requirements and remove JDK 8 warnings
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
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

dependencies {
coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

// Apply Google Services plugin only if the config file exists
val googleServicesFile = file("google-services.json")
if (googleServicesFile.exists()) {
    apply(plugin = "com.google.gms.google-services")
}
