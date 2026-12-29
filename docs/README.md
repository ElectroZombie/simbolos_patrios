# Símbolos Nacionales — Developer README

**Símbolos Nacionales** (`simbolos_nacionales_ult`, v1.7.7) is a Flutter mobile app to
learn and study Cuba's national symbols and patriotic attributes, structured as a linear
6-chapter course with locally persisted progress.

This is the developer entry point. For end-user guidance see
[`GUIDELINES.md`](GUIDELINES.md); for AI-agent onboarding see the root
[`AGENTS.md`](../AGENTS.md).

## Contents

- [Requirements](#requirements)
- [Setup](#setup)
- [Run](#run)
- [Test](#test)
- [Build](#build)
- [Project layout](#project-layout)
- [Where to find everything](#where-to-find-everything)

## Requirements

| Component | Version |
|---|---|
| Flutter SDK | 3.22.0 original · 3.47.9 in current rebuild (Dart SDK `>=3.4.0 <4.0.0`) |
| Java | 17.0.15+6 |
| SQLite 3 | 3.49.2 |
| Android SDK | 31.0.0 |
| Tested on | Linux x64 (Manjaro) · Android 14 (SM A245M) |

Dependencies are declared in `pubspec.yaml`:
`sqflite`, `shared_preferences`, `path`, `provider`, `url_launcher`; dev:
`flutter_test`, `flutter_lints`, `sqflite_common_ffi`.

## Setup

```bash
flutter pub get
```

Android toolchain notes (this PC's cached Gradle/AGP/Kotlin) are in
[`../BUILD_ANDROID.md`](../BUILD_ANDROID.md).

## Run

```bash
flutter run                    # on an attached device/emulator
flutter run -d linux           # Linux desktop (uses sqflite FFI → testdb.db)
```

On first launch the app seeds the 6 chapters into the local database.

## Test

```bash
flutter test                   # no tests exist yet — add under test/
flutter analyze                # static analysis (flutter_lints)
```

There is currently **no** `test/` directory. Adding the first widget/unit test is a
tracked item in [`MISSING_ELEMENTS.md`](MISSING_ELEMENTS.md).

## Build

```bash
flutter build apk --debug      # debug APK
flutter build apk --release    # release APK
```

Output lands in `build/app/outputs/flutter-apk/`. Release builds are signed with the
debug key by default (see `android/app/build.gradle`).

## Project layout

```
lib/
├── main.dart          # entry point, DB init, MaterialApp + named routes, ChapterProvider
├── views/             # screens (LandingView, ContextualMap, ChapterInfo)
├── providers/         # ChapterProvider, LanguageProvider
├── services/          # DBService, ChapterService
├── models/            # ChapterModel
├── structs/           # ContextualIcon, InfoSheetData
├── styles/            # button_style.dart
├── widgets/           # gradient, info_sheet, confirmDialogWidget, errorDialogWidget
└── utils/             # enum_types.dart, tuple.dart
assets/
├── images/            # UI + chapter images (info_<id>_<n>.png)
└── json/              # chapter_info_<id>.json (chapter text)
android/               # Android platform project
linux/                 # Linux desktop runner
informacion/          # source multimedia material (git-ignored, not shipped)
```

Full architecture: [`ARCHITECTURE.md`](ARCHITECTURE.md).

## Where to find everything

| Doc | Purpose |
|---|---|
| [`README.md`](README.md) | This file — setup, build, run, test |
| [`GUIDELINES.md`](GUIDELINES.md) | End users: install, usage, FAQ, troubleshooting |
| [`TODO.md`](TODO.md) | Roadmap (done + pending) |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Conventions, rules, workflow, licensing |
| [`ARCHITECTURE.md`](ARCHITECTURE.md) | Software architecture and engineering |
| [`STYLES.md`](STYLES.md) | Visual styles (colors, typography, components) |
| [`MISSING_ELEMENTS.md`](MISSING_ELEMENTS.md) | Missing elements by priority |
| [`../AGENTS.md`](../AGENTS.md) | AI-agent onboarding |

There is no programmatic API and no external SaaS integration, so `API.md` and
`SAAS.md` are intentionally absent.