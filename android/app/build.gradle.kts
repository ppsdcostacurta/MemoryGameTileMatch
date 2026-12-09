plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.ppsdcostacurta.memory_game_tile_match"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileSdk = 36

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.ppsdcostacurta.memory_game_tile_match"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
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

tasks.configureEach {
    // Catch both APK and AAB assemble/bundle tasks
    if (name.endsWith("Release") || name.endsWith("Debug") ||
        name.contains("Bundle", ignoreCase = true)) {

        val isRelease = name.contains("Release", ignoreCase = true)
        val isBundle  = name.contains("Bundle", ignoreCase = true)

        val sourceName = when {
            isBundle && isRelease -> "app-release.aab"
            isBundle             -> "app-debug.aab"          // rare, but safe
            isRelease            -> "app-release.apk"
            else                 -> "app-debug.apk"
        }

        val targetName = when {
            isBundle && isRelease -> "MGTM.aab"
            isBundle             -> "MGTM-debug.aab"
            isRelease            -> "MGTM.apk"
            else                 -> "MGTM-debug.apk"
        }

        doLast {
            // APKs live here
            val apkDir = File(rootProject.projectDir.parentFile, "build/app/outputs/flutter-apk")
            // AABs live here
            val aabDir = File(rootProject.projectDir.parentFile, "build/app/outputs/bundle/${if (isRelease) "release" else "debug"}")

            val sourceDir  = if (isBundle) aabDir else apkDir
            val sourceFile = File(sourceDir, sourceName)

            if (sourceFile.exists()) {
                sourceFile.copyTo(File(sourceDir, targetName), overwrite = true)
                println("→ Copied ${sourceFile.name} → $targetName")
            }
        }
    }
}