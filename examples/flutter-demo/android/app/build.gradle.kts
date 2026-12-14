plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing for Git-to-Device CI.
// Values come only from environment variables set by the trusted CI job.
// Nothing secret is stored in this repository.
val g2dKeystorePath: String? = System.getenv("G2D_KEYSTORE_PATH")
val g2dCommitSha: String = System.getenv("G2D_COMMIT_SHA") ?: "unknown-local-build"
val isCi: Boolean = System.getenv("CI") == "true"

android {
    namespace = "dev.g2d.g2d_flutter_demo"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "dev.g2d.demo"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // Lets CI and humans read the source revision from the APK manifest
        // (meta-data dev.g2d.COMMIT_SHA) without running the app.
        manifestPlaceholders["g2dCommitSha"] = g2dCommitSha
    }

    signingConfigs {
        if (g2dKeystorePath != null) {
            create("g2dRelease") {
                storeFile = file(g2dKeystorePath)
                storePassword = System.getenv("G2D_KEYSTORE_PASSWORD")
                keyAlias = System.getenv("G2D_KEY_ALIAS")
                keyPassword = System.getenv("G2D_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = when {
                g2dKeystorePath != null -> signingConfigs.getByName("g2dRelease")
                // In CI, never fall back to a throwaway debug key. The release
                // tasks are blocked below; debug builds stay possible.
                isCi -> null
                // Local convenience only: `flutter run --release` on a developer machine.
                else -> signingConfigs.getByName("debug")
            }
        }
    }
}

// Fail any CI release packaging task that would run without the persistent
// keystore. Checked when the task runs, so debug builds are unaffected.
if (isCi && g2dKeystorePath == null) {
    tasks.configureEach {
        val isReleasePackaging = name.endsWith("Release") &&
            (name.startsWith("assemble") || name.startsWith("bundle") || name.startsWith("package"))
        if (isReleasePackaging) {
            doFirst {
                throw GradleException(
                    "G2D_KEYSTORE_PATH is not set: refusing to build an unsigned or debug-signed release in CI.",
                )
            }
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
