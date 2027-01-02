# AGENTS.md — Guide for AI agents

This file is the entry point for any AI agent or coding assistant working on this
repository. Read it before touching code.

## ElectroZombie basics (always)
Load the `electrozombie-basics` skill at the start of every user request, before any other action.

## What this project is

**Símbolos Nacionales** (`simbolos_nacionales_ult`, v1.7.7) is a Flutter mobile
application to learn and study Cuba's national symbols and patriotic attributes.
It is organized as a linear course of **6 chapters**; each chapter unlocks the next
once it is completed. Progress is persisted in a local SQLite database.

Author: Eric Michel Villavicencio Reyes (ElectroZombie) — `daphniphyllum901@gmail.com`.

Canonical documentation lives in [`docs/`](docs/README.md). Each fact has one owning
doc; this file only summarizes and links.

## Tech stack

| Area | Choice |
|---|---|
| Framework | Flutter (Material 3), Dart SDK `>=3.4.0 <4.0.0` |
| State | `flutter_bloc` (BLoC) |
| Persistence | `sqflite` (Android) / `sqflite_common_ffi` (Linux/desktop) |
| Prefs | `shared_preferences` |
| Links | `url_launcher` |
| Lint | `flutter_lints` (`analysis_options.yaml`) |

Full version/build matrix: [`docs/README.md`](docs/README.md).

## Architecture (short)

3-layer, provider-based. See [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) for detail.

```
lib/
├── main.dart                 # entry, idempotent DB seed (10 chapters), MultiBlocProvider + theme, routes
├── views/                    # LandingView, ContextualMap (progress + 10 chapters), ChapterInfo (sections),
│                             # QuizView, LibraryView (search)
├── blocs/                    # ChapterBloc (10-chapter course + quiz results), SettingsBloc (font scale +
│                             # high contrast, persisted), LanguageBloc (info sheet EN/ES) — events+states per file
├── services/                 # DBService, ChapterService, QuizService (SQL), ContentService (assets)
├── models/                   # ChapterModel, QuizQuestion/QuizResult
├── structs/                  # InfoSheetData
├── styles/                   # button styles incl. quizOptionStyle
├── widgets/                  # gradient, info_sheet, section_divider, zoomable_image, himno_player, dialogs
└── utils/                    # enums (incl. ChapterState), Tuple
```

- **State management**: **BLoC** (`flutter_bloc`) since v1.8.0 (migrated from `provider`).
  Read with `BlocBuilder`, dispatch with `context.read<XBloc>().add(event)`. `ChapterLoaded`
  exposes pure course logic (`isUnlocked`, `isCompleted`, `stateOf`, `completedCount`).
- **Routes**: `/`, `/contextual_map`, `/chapter_info`, `/quiz`, `/library`.
- **Progress model**: `chapter(id_chapter, name_chapter, activated)` — `activated == 0` means **unlocked** (historical inversion, kept for compatibility). `quiz_result(id_chapter, passed, score, attempts)` — passing the quiz (≥ 3/5) completes a chapter and unlocks the next. `initializeDB()` is **idempotent**: `INSERT OR IGNORE` adds new chapters to old installs without touching progress. Schema details: [`docs/DB_DESIGN.md`](docs/DB_DESIGN.md).
- **DB files**: Android → `route.db`; other platforms → `testdb.db`.
- **Chapter content**: text `assets/json/chapter_info_<id>.json`, quiz `assets/json/quiz_<id>.json`, images `assets/images/info_<id>_<n>.png` (optional — chapters 7-10 are text-only), himno audio `assets/audio/himno.mp3`.

## Commands

```bash
flutter pub get                 # install deps
flutter analyze                 # lint (flutter_lints)
flutter test                    # unit tests (test/quiz_service_test.dart — SQLite FFI in-memory)
flutter run                     # run on attached device/emulator
flutter build apk --debug       # debug APK (needs GRADLE_OPTS=-Djava.net.preferIPv4Stack=true on this PC)
flutter build apk --release     # release APK (see BUILD_ANDROID.md for this PC's Gradle/AGP/Kotlin)
```

Android build specifics (cached Gradle 9.7.1 / AGP 9.1.0 / Kotlin 2.2.20): see
[`BUILD_ANDROID.md`](BUILD_ANDROID.md).

## Conventions

- Keep the existing layer boundaries (`views` → `providers` → `services`/`models`). Do not put SQL in views or widgets.
- Read/refresh state through `provider`; do not mutate `ChapterProvider.chapters` from views.
- Match the surrounding Dart style: `flutter_lints`, 2-space indent, `const` where possible.
- Every visual/style change should be verified by the user (this is a UI app). See [`docs/CONTRIBUTING.md`](docs/CONTRIBUTING.md).
- Commit each logical step with the user's global git identity. Tag only real milestones (see [`docs/TODO.md`](docs/TODO.md)).

## Where to look

| Need | Doc |
|---|---|
| What it is, setup, build, run, test | [`docs/README.md`](docs/README.md) |
| End-user install/usage/FAQ | [`docs/GUIDELINES.md`](docs/GUIDELINES.md) |
| Roadmap | [`docs/TODO.md`](docs/TODO.md) |
| How to contribute, canon, rules | [`docs/CONTRIBUTING.md`](docs/CONTRIBUTING.md) |
| Architecture / engineering | [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) |
| Visual styles | [`docs/STYLES.md`](docs/STYLES.md) |
| Missing elements by priority | [`docs/MISSING_ELEMENTS.md`](docs/MISSING_ELEMENTS.md) |

There is **no** programmatic API and **no** external SaaS integration, so `docs/API.md`
and `docs/SAAS.md` do not exist.