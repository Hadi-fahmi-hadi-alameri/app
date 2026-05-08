// 1. قسم تعريف المكتبات وخدمات جوجل
buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        // سطر الربط مع فايربيس (جوجل سيرفس)
        classpath("com.google.gms:google-services:4.4.1")
    }
}

// 2. إعدادات المستودعات لجميع المشاريع
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// 3. إعدادات مسارات بناء المشروع (الموجودة في صورتك الأصلية)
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

// 4. مهمة تنظيف المشروع
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}