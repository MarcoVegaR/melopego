import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val releaseKeyPropertiesFile = rootProject.file("key.properties")
val releaseKeyProperties = Properties().apply {
    if (releaseKeyPropertiesFile.isFile) {
        releaseKeyPropertiesFile.inputStream().use { load(it) }
    }
}
val releaseStoreFilePath = releaseKeyProperties.getProperty("storeFile")
val releaseStoreFile = releaseStoreFilePath?.let { rootProject.file(it) }
val releaseKeyAlias = releaseKeyProperties.getProperty("keyAlias")
val releaseStorePassword = releaseKeyProperties.getProperty("storePassword")
val releaseKeyPassword = releaseKeyProperties.getProperty("keyPassword")
val releaseSigningError = when {
    !releaseKeyPropertiesFile.isFile ->
        "Release signing is not configured. Create android/key.properties from android/key.properties.example."
    listOf(
        releaseStoreFilePath,
        releaseKeyAlias,
        releaseStorePassword,
        releaseKeyPassword,
    ).any { it.isNullOrBlank() } ->
        "Release signing properties are incomplete. Set storeFile, keyAlias, storePassword and keyPassword."
    releaseStoreFile?.isFile != true ->
        "The release keystore specified by storeFile does not exist."
    else -> null
}
val releaseTaskRequested = gradle.startParameter.taskNames.any {
    it.contains("release", ignoreCase = true)
}

if (releaseTaskRequested && releaseSigningError != null) {
    throw org.gradle.api.GradleException(releaseSigningError)
}

android {
    namespace = "com.caracoders.melopego"
    compileSdk = 36
    ndkVersion = "28.2.13676358"

    signingConfigs {
        create("release") {
            if (releaseSigningError == null) {
                storeFile = requireNotNull(releaseStoreFile)
                storePassword = releaseStorePassword
                keyAlias = releaseKeyAlias
                keyPassword = releaseKeyPassword
            }
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.caracoders.melopego"
        minSdk = 24
        targetSdk = 36
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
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
