// 🔧 Déclaration des dépôts globaux
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// 🔧 Ajout du plugin Google Services
buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        classpath("com.google.gms:google-services:4.4.2") // 👈 AJOUT IMPORTANT
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}

// 🔧 Nettoyage
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
