// AGP compiles Kotlin itself; this sets the Kotlin version it uses.
buildscript {
  dependencies {
    classpath(libs.kotlin.gradle.plugin)
  }
}

plugins {
  alias(libs.plugins.android.library)
  `maven-publish`
}

android {
  namespace = "dev.mango.labs.auth.biometric"
  compileSdk {
    version = release(37) { minorApiLevel = 2 }
  }

  defaultConfig {
    minSdk = 23
    consumerProguardFiles("consumer-rules.pro")
  }

  buildTypes {
    release {
      isMinifyEnabled = false
      proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
    }
  }
  compileOptions {
    sourceCompatibility = JavaVersion.VERSION_17
    targetCompatibility = JavaVersion.VERSION_17
  }
  kotlin {
    compilerOptions {
      jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
    }
  }
  testOptions {
    unitTests.isIncludeAndroidResources = true
  }
  publishing {
    singleVariant("release") {
      withSourcesJar()
    }
  }
}

dependencies {
  implementation(libs.androidx.core.ktx)
  implementation(libs.androidx.biometric)

  testImplementation(libs.junit)
  testImplementation(libs.mockk)
  testImplementation(libs.robolectric)
  testImplementation(libs.androidx.test.core)
}

publishing {
  publications {
    register<MavenPublication>("release") {
      groupId = "dev.mango.labs"
      artifactId = "biometric-auth"
      version = providers.gradleProperty("LIB_VERSION").get()

      afterEvaluate {
        from(components["release"])
      }
    }
  }
  repositories {
    maven {
      name = "GitHubPackages"
      url = uri("https://maven.pkg.github.com/mango-labs-dev/biometric-auth-android")
      credentials {
        username = providers.gradleProperty("gpr.user").orElse(providers.environmentVariable("GITHUB_ACTOR")).getOrElse("")
        password = providers.gradleProperty("gpr.token").orElse(providers.environmentVariable("GITHUB_TOKEN")).getOrElse("")
      }
    }
  }
}
