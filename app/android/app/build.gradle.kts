plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "build.didi.foreman"
    // Newer than Flutter's own default (36), because androidx.core 1.19 and later need it. It only
    // chooses the Android APIs the build sees: targetSdk, which changes how the app runs, stays
    // Flutter's.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "build.didi.foreman"
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // The release job passes the real key in these variables. Every other build, and the release
    // job until Didi has made that key, uses the temporary one, which is public
    // (docs/runbooks/android-app.md).
    val keyFile = providers.environmentVariable("ANDROID_KEY_FILE").orNull
    signingConfigs {
        create("app") {
            storeType = "PKCS12"
            if (keyFile != null) {
                val password = providers.environmentVariable("ANDROID_KEY_PASSWORD").get()
                storeFile = file(keyFile)
                storePassword = password
                keyAlias = "foreman"
                keyPassword = password
            } else {
                storeFile = file("temporary-key.p12")
                storePassword = "temporary"
                keyAlias = "foreman"
                keyPassword = "temporary"
            }
        }
    }

    buildTypes {
        all {
            signingConfig = signingConfigs.getByName("app")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    // FileProvider, which hands a downloaded version to Android's installer.
    implementation("androidx.core:core:1.20.0")
    // Passkeys. The second one hands them to Google's password manager before Android 14.
    implementation("androidx.credentials:credentials:1.6.0")
    implementation("androidx.credentials:credentials-play-services-auth:1.6.0")
}
