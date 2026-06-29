buildscript {
    val kotlinVersion = "1.9.0"
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlinVersion")
        // Plugin Google Services resmi versi Kotlin DSL untuk Firebase Online
        classpath("com.google.gms:google-services:4.4.1")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// PERBAIKAN DI SINI: Menggunakan rootProject.projectDir
rootProject.layout.buildDirectory.set(rootProject.projectDir.resolve("../build"))

subprojects {
    project.evaluationDependsOn(":app")
}

subprojects {
    val newBuildDir = rootProject.layout.buildDirectory.get().asFile.resolve(project.name)
    project.layout.buildDirectory.set(newBuildDir)
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}