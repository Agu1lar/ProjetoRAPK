plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.rapk.relatorios"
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
        applicationId = "com.rapk.relatorios"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Configure signing and release build hardening. Use environment variables to provide keystore details
    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            isDebuggable = false

            // If RELEASE_KEYSTORE_PATH (+ other vars) are provided in the environment, create a release signing config
            val keystorePath: String? = System.getenv("RELEASE_KEYSTORE_PATH")
            if (keystorePath != null && keystorePath.isNotBlank()) {
                val ksPassword = System.getenv("RELEASE_KEYSTORE_PASSWORD") ?: ""
                val keyAlias = System.getenv("RELEASE_KEY_ALIAS") ?: ""
                val keyPassword = System.getenv("RELEASE_KEY_PASSWORD") ?: ""
                signingConfigs.create("release") {
                    storeFile = file(keystorePath)
                    storePassword = ksPassword
                    this.keyAlias = keyAlias
                    this.keyPassword = keyPassword
                }
                signingConfig = signingConfigs.getByName("release")
            } else {
                // fallback to debug signing to avoid breaking existing developer builds
                signingConfig = signingConfigs.getByName("debug")
            }

            // Apply ProGuard/R8 rules
            proguardFiles(getDefaultProguardFile("proguard-android.txt"), "proguard-rules.pro")
        }
    }
}

flutter {
    source = "../.."
}
