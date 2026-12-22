import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.example.tankhah"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.tankhah"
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

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = keystoreProperties["storeFile"]?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String
        }
    }

    buildTypes {
        // 🌟 DEV-5: نسخه‌ی debug (flutter run) هم با همان کلیدِ release امضا می‌شود.
        // ANDROID_ID (و در نتیجه شناسه‌ی دستگاه در محدودیتِ دستگاه) به کلیدِ امضا بسته است؛ با
        // کلیدِ debugِ جدا، یک گوشی با flutter run و با APKِ سایت دو «دستگاه» حساب می‌شد و به
        // سقفِ دستگاه می‌خورد. مزیتِ دیگر: نصبِ debug روی نسخه‌ی سایت (و برعکس) دیگر حذفِ برنامه
        // و پاک‌شدنِ داده‌ها را لازم ندارد.
        debug {
            signingConfig = signingConfigs.getByName("release")
        }
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            // 🧱        
            // signingConfig = signingConfigs.getByName("debug")
            // 🧪        
            signingConfig = signingConfigs.getByName("release")
            // ✅
            isMinifyEnabled = true
            isShrinkResources = true
            // 🧱 
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )  
            // 🧪
            //proguardFiles("proguard-rules.pro")  
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
  coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    
// سایر وابستگی‌ها...
  implementation("com.google.android.play:core:1.10.3")
}

flutter {
    source = "../.."
}
