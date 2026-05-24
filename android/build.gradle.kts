// 1. Bloco de plugins: Aqui você define as ferramentas que o projeto vai usar
plugins {
    // O Flutter gerencia as versões desses três automaticamente
    id("com.android.application") apply false
    id("kotlin-android") apply false
    id("dev.flutter.flutter-gradle-plugin") apply false
    
    // Definimos a versão do Google Services apenas aqui
    id("com.google.gms.google-services") version "4.4.2" apply false
}

// 2. Configurações gerais de repositórios
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// 3. Lógica de diretórios de Build (Padrão do Flutter)
val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}

// 4. Tarefa para limpar o projeto
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}