plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.my_classroom"

    // Mantén las versiones que expone Flutter
    compileSdk = flutter.compileSdkVersion

    // 🔧 Fuerza NDK 27 para que coincida con los plugins (file_picker, open_filex, etc.)
    ndkVersion = "27.0.12077973"
    // (si tenías `ndkVersion = flutter.ndkVersion`, lo reemplazamos por la línea anterior)

    // ✅ Usa Java 17 (recomendado por AGP 8.x y plugins actuales)
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    defaultConfig {
        applicationId = "com.example.my_classroom"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // Firma de debug para poder correr --release sin keystore propia
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
