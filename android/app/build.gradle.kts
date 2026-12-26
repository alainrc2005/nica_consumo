plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.nicasoph.nicaconsumo"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    defaultConfig {
        applicationId = "com.nicasoph.nicaconsumo"
        // Regla del workspace: Android 8.0 (API 26) o superior.
        minSdk = 26
        targetSdk = 35
        versionCode = 1
        versionName = "1.0.0"
        // El plugin de Flutter reemplaza los abiFilters por sus plataformas por defecto
        // (arm, arm64 y x86_64). Se vuelven a fijar aquí para que el APK sea solo arm64-v8a.
        ndk {
            abiFilters.clear()
            abiFilters.add("arm64-v8a")
        }
    }

    buildTypes.configureEach {
        ndk {
            abiFilters.clear()
            abiFilters.add("arm64-v8a")
        }
    }

    buildTypes {
        release {
            // Firma con la clave de depuración para que `flutter build apk --release`
            // genere un APK instalable sin necesitar un keystore propio.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
