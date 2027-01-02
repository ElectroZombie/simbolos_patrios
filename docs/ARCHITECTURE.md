# Architecture — Símbolos Nacionales

Flutter application, Material 3, structured as a 3-layer **BLoC**-based app. This doc
owns the software/engineering architecture. Structure overview lives in
[`README.md`](README.md#project-layout); the database schema in
[`DB_DESIGN.md`](DB_DESIGN.md); visual details in [`STYLES.md`](STYLES.md).

## State management

**BLoC** (`flutter_bloc`) since v1.8.0 — migrated from `provider`/`ChangeNotifier` in one
logical step (per the project's state-management directive). Three blocs, each in
`lib/blocs/<name>.dart` with its events and states in the same file:

| Bloc | Events | States | Scope |
|---|---|---|---|
| `ChapterBloc` | `LoadChapters`, `QuizPassed(id, score)`, `ResetProgress` | `ChapterLoading`, `ChapterLoaded(chapters, quizResults)`, `ChapterError` | App-wide (`MultiBlocProvider` at the root) |
| `SettingsBloc` | `LoadSettings`, `ChangeFontScale(Δ)`, `ToggleHighContrast` | `SettingsState(fontScale, highContrast)` (persisted) | App-wide |
| `LanguageBloc` | `ChangeLanguage` | `LanguageState(language)` | Scoped inside the info bottom sheet |

`ChapterLoaded` holds all derived course logic as **pure, testable** methods —
`isUnlocked`, `isCompleted`, `stateOf(id) → ChapterState`, `completedCount`,
`getChapter(id)` (see `test/chapter_state_test.dart`). Views render with
`BlocBuilder`/`BlocSelector` and dispatch with `context.read<Bloc>().add(event)`.

## Layers

```
views/  ──BlocBuilder / context.read──▶  blocs/  ──calls──▶  services/ ──uses──▶ models/
 (UI)         (state + events)              (data access)         (data)
```

- **views/** — Screens only. No SQL, no business rules. Read state via `BlocBuilder`,
  dispatch events via `context.read<XBloc>().add(...)`, navigate.
- **blocs/** — `Bloc<Event, State>` classes; events and states co-located per bloc.
- **services/** — `DBService` (lifecycle: open DB, seed, query) delegates SQL to
  `ChapterService` (`chapter` table) and `QuizService` (`quiz_result` table).
  `ContentService` reads bundled JSON (chapter texts, quizzes). Audio (`audioplayers`) and
  TTS (`flutter_tts`) glue lives in the `HimnoPlayer` widget and the `ChapterInfo` State —
  pure platform glue, no business logic.
- **models/** — plain data (`ChapterModel`, `QuizQuestion`, `QuizResult`) with `toMap()` /
  `fromJson()`.
- **structs/** — lightweight value objects (`InfoSheetData`).
- **styles/**, **widgets/**, **utils/** — cross-cutting helpers (see below).

## App entry (`main.dart`)

1. `WidgetsFlutterBinding.ensureInitialized()`.
2. Platform-specific DB init: **Linux/desktop** sets `sqfliteFfiInit()` +
   `databaseFactory = databaseFactoryFfi`. Then `DBService.initializeDB()` (idempotent —
   seeds chapters 1..10 and the `quiz_result` table without touching existing progress).
3. `runApp(MainApp)` → `MultiBlocProvider` (`ChapterBloc` auto-loads, `SettingsBloc`
   loads prefs) → `BlocBuilder<SettingsBloc>` chooses the theme → `MaterialApp`.

## Navigation

Named routes declared in `main.dart`:

| Route | Widget | Args |
|---|---|---|
| `/` | `LandingView` | — |
| `/contextual_map` | `ContextualMap` | — |
| `/chapter_info` | `ChapterInfo` | `ChapterModel` (via `settings.arguments`) |
| `/quiz` | `QuizView` | `int` chapter id |
| `/library` | `LibraryView` | — |

`ChapterInfo` loads its content in `didChangeDependencies` (route args → `ContentService`).

## Data layer

Owned by [`DB_DESIGN.md`](DB_DESIGN.md). Summary: `chapter` (10 rows, `activated` inverted:
`0` = unlocked) and `quiz_result` (created idempotently with `CREATE TABLE IF NOT EXISTS`,
no `onUpgrade`). Passing a quiz (≥ 3 of 5) completes a chapter and unlocks the next.

## Content assets

- Text: `assets/json/chapter_info_<id>.json` — a JSON array of `{ "info": "..." }` objects.
- Quiz: `assets/json/quiz_<id>.json` — array of `{ question, options[4], answer }`.
- Images: `assets/images/info_<id>_<n>.png` (per paragraph `n`; optional — chapters 7-10
  are text-only).
- Audio: `assets/audio/himno.mp3` (recorded Himno Nacional, played in chapter 2).
- The `<id>` must match `id_chapter` (1..10). Adding a chapter means adding the info JSON,
  quiz JSON, (optional) images, and the seed entry in `DBService.chapterNames`.
- Sources: chapter texts are original syntheses based on EcuRed
  (<https://www.ecured.cu>) and Wikipedia ES (<https://es.wikipedia.org>, CC BY-SA 4.0),
  last revised January 2027. Reused wording from Wikipedia is CC BY-SA; keep the
  attribution here when editing content.

## Cross-cutting

- **styles/button_style.dart** — `buttonStyle`, `iconButtonStyle`, `iconButtonEnabledStyle`,
  `dialogButtonStyle`, `quizOptionStyle`, all built from the `ColorScheme`.
- **widgets/** — `gradient()` background, `info_sheet` bottom sheet (EN/ES via `LanguageBloc`),
  `section_divider`, `zoomable_image`, `himno_player`, `confirmDialogWidget`,
  `errorDialogWidget`.
- **utils/** — `enum_types.dart` (`InputTypes`, `LanguageEnum`, `LinkTypes`, `ChapterState`),
  `tuple.dart`.

## Engineering notes / constraints

- Automated gates: `flutter analyze` (must stay at "No issues found!") and `flutter test`
  (`test/quiz_service_test.dart`, `test/chapter_state_test.dart`).
- Keep SQL inside `services/`; keep state mutations inside `blocs/`.
- Platform branching lives in `main.dart` and `DBService._openDB()` only.
- UI is heavily `MediaQuery`-driven (percentage-based sizing); changes there are visual and
  must be user-verified (see `CONTRIBUTING.md`).