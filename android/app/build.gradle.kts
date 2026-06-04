plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.zincirikirma.zinciri_kirma"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_21
        targetCompatibility = JavaVersion.VERSION_21
    }

    defaultConfig {
        applicationId = "com.zincirikirma.zinciri_kirma"
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    configurations.all {
        resolutionStrategy {
            force("androidx.core:core:1.13.1")
            force("androidx.core:core-ktx:1.13.1")
            force("androidx.fragment:fragment:1.8.0")
            force("androidx.activity:activity:1.9.0")
            force("androidx.lifecycle:lifecycle-runtime:2.8.0")
            force("androidx.lifecycle:lifecycle-viewmodel:2.8.0")
            force("androidx.lifecycle:lifecycle-livedata:2.8.0")
            force("androidx.lifecycle:lifecycle-livedata-core:2.8.0")
            force("androidx.lifecycle:lifecycle-livedata-core-ktx:2.8.0")
            force("androidx.lifecycle:lifecycle-viewmodel-savedstate:2.8.0")
            force("androidx.lifecycle:lifecycle-process:2.8.0")
            force("androidx.window:window:1.3.0")
            force("androidx.window:window-java:1.3.0")
            force("androidx.annotation:annotation-experimental:1.4.0")
            force("androidx.exifinterface:exifinterface:1.3.7")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_21
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
