allprojects {
    repositories {
        google()
        mavenCentral()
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

// yandex_mapkit 4.3.0 gives every pin a new texture id. Copy the cached controller over the plugin source.
subprojects {
    if (name != "yandex_mapkit") return@subprojects
    val source = rootProject.file(
        "patches/yandex_mapkit/PlacemarkMapObjectController.java",
    )
    val dest = file(
        "src/main/java/com/unact/yandexmapkit/lite/PlacemarkMapObjectController.java",
    )
    if (source.exists() && (!dest.exists() || source.readText() != dest.readText())) {
        source.copyTo(dest, overwrite = true)
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
