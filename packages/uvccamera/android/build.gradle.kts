plugins {
    id("com.android.library")
}

version = run {
    val pubspecContent = file("../pubspec.yaml").readText()
    val pubspecVersionMatch = Regex("version:\\s+(.*)").find(pubspecContent)
    val pubspecVersion = pubspecVersionMatch?.groupValues?.get(1)
    pubspecVersion ?: "0.0.0-SNAPSHOT"
}

android {
    namespace = "org.uvccamera.flutter"
    compileSdk = 34

    defaultConfig {
        minSdk = 21
        // VTQ: sin esto el build release (R8) rompe la librería nativa.
        consumerProguardFiles("consumer-rules.pro")
    }

    // VTQ: la librería nativa (libusb/libuvc/libUVCCamera de org.uvccamera:lib 0.0.13)
    // vive en native/ con una corrección para controladores USB MediaTek.
    // Las .so ya compiladas están en src/main/jniLibs; para recompilarlas:
    // native/build_native.ps1 (necesita el NDK). Así la app se compila sin NDK.

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}

dependencies {
    implementation("androidx.annotation:annotation:1.9.1")
    testImplementation("junit:junit:4.13.2")
    testImplementation("org.mockito:mockito-core:5.0.0")
}
