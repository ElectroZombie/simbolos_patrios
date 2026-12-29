# Android Build Guide (This PC)

Instructions to build the `educative_software` APK using the Gradle/AGP/Kotlin versions already
cached on this machine (no re-downloading artifacts).

## Versions used (cached on this machine)

| Component | Version | Cache location |
|---|---|---|
| Gradle | **9.7.1** (`-all`) | `~/.gradle/wrapper/dists/gradle-9.7.1-all/` |
| AGP (Android Gradle Plugin) | **9.1.0** | `~/.gradle/caches/modules-2/files-2.1/com.android.tools.build/gradle/9.1.0/` |
| Kotlin | **2.2.20** | `~/.gradle/caches/modules-2/files-2.1/org.jetbrains.kotlin/kotlin-gradle-plugin/2.2.20/` |

> These are the same versions used by the `cadeca_info` project, which already builds successfully on this PC.

## Files modified (already applied)

### 1. `android/gradle/wrapper/gradle-wrapper.properties`

```properties
distributionBase=GRADLE_USER_HOME
distributionPath=wrapper/dists
zipStoreBase=GRADLE_USER_HOME
zipStorePath=wrapper/dists
distributionUrl=https\://services.gradle.org/distributions/gradle-9.7.1-all.zip
```

### 2. `android/settings.gradle`

```groovy
plugins {
    id "dev.flutter.flutter-plugin-loader" version "1.0.0"
    id "com.android.application" version "9.1.0" apply false
    id "org.jetbrains.kotlin.android" version "2.2.20" apply false
}
```

### 3. `android/app/build.gradle`

Add `kotlinOptions` inside the `android` block (jvmTarget must match `compileOptions`):

```groovy
android {
    // ...
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
    }

    kotlinOptions {
        jvmTarget = "1.8"
    }
    // ...
}
```

### 4. `android/gradle.properties` (already correct)

```properties
org.gradle.jvmargs=-Xmx4G -XX:+HeapDumpOnOutOfMemoryError
android.useAndroidX=true
android.enableJetifier=true
android.builtInKotlin=false
android.newDsl=false
```

## Build

```bash
cd educative_software
flutter build apk --debug
# or for release:
flutter build apk --release
```

The APK is placed in `build/app/outputs/flutter-apk/`.

## Known warnings (non-blocking)

- **Kotlin 2.2.20 will soon be dropped** by Flutter → when migrating to Built-in Kotlin,
  bump to Kotlin ≥ 2.3.20.
- **KGP deprecated** → Flutter recommends migrating to "Built-in Kotlin":
  <https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin/for-app-developers>
- `source/target value 8 is obsolete` → resolved by raising `sourceCompatibility`/`targetCompatibility`
  to 11 or 17 when Flutter requires it.

## Network fix (this PC)

`repo.maven.apache.org` resolves to IPv6-only addresses on this network, so Gradle
times out downloading dependencies (`Temporary failure in name resolution` /
`Read timed out`). Force IPv4 on the Gradle daemon:

```bash
export GRADLE_OPTS="-Djava.net.preferIPv4Stack=true"
flutter build apk --debug
```

All Kotlin 2.2.20 transitive jars (`kotlin-util-io`, `kotlin-daemon-client`,
`kotlin-native-utils`, `kotlin-build-tools-api`, `kotlin-util-klib`,
`failureaccess`, `commons-codec`, `commons-lang3`) are now in the local Gradle
cache, so subsequent builds run in ~3 minutes.

## Notes

- If the project is moved to a different path, delete `build/` and `android/.gradle/` to avoid
  stale `CMakeCache.txt` errors pointing to old paths.
- Artifacts are reused from Gradle's global cache (`~/.gradle/`); no internet is needed for
  Gradle/AGP/Kotlin themselves — only for new Flutter plugin dependencies that aren't cached yet.
- Verified working 2026-12: debug APK built (Flutter 3.47.9) and installed on an
  Android 14 device (SM A245M).
