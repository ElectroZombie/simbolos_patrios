# Architecture — Símbolos Nacionales

Flutter application, Material 3, structured as a 3-layer provider-based app. This doc
owns the software/engineering architecture. Structure overview lives in
[`README.md`](README.md#project-layout); visual details in [`STYLES.md`](STYLES.md).

## Layers

```
views/  ──reads/writes──▶  providers/  ──calls──▶  services/ ──uses──▶ models/
 (UI)         (state)                    (data access)        (data)
```

- **views/** — Screens only. No SQL, no business rules. Read state via `Provider.of` /
  `Consumer`, call provider methods, navigate.
- **providers/** — `ChangeNotifier`s holding UI state.
- **services/** — `DBService` (lifecycle: open DB, seed, query) delegates SQL to
  `ChapterService` (statements against the `chapter` table).
- **models/** — plain data (`ChapterModel`) with `toMap()`.
- **structs/** — lightweight value objects (`ContextualIcon`, `InfoSheetData`).
- **styles/**, **widgets/**, **utils/** — cross-cutting helpers (see below).

## App entry (`main.dart`)

1. `WidgetsFlutterBinding.ensureInitialized()`.
2. Read `isFirstTime` from `SharedPreferences`.
3. Platform-specific DB init:
   - **Linux/desktop**: `sqfliteFfiInit()` + `databaseFactory = databaseFactoryFfi`, then `DBService.initializeDB()`.
   - **Android/other**: if first run, `DBService.initializeDB()` and clear the flag.
4. `runApp(MainApp)` → top-level `ChangeNotifierProvider<ChapterProvider>` →
   `MaterialApp` (Material 3 theme, routes).

## State providers

| Provider | Scope | Responsibility |
|---|---|---|
| `ChapterProvider` | App-wide (root of `MaterialApp`) | Loads chapters from DB into `chapters[]`; `activateNextChapter`, `cleanProgress`, `loadChapters`, `setValues`. |
| `LanguageProvider` | Scoped inside the info bottom sheet | Toggles `LanguageEnum.en` ↔ `es` for that sheet only. |

Note: `ChapterProvider.chapters` starts with one placeholder `nullChapter()` and appends
the DB rows in `loadChapters()`; views index it from 1..6.

## Navigation

Named routes declared in `main.dart`:

| Route | Widget | Args |
|---|---|---|
| `/` | `LandingView` | — |
| `/contextual_map` | `ContextualMap` | — |
| `/chapter_info` | `ChapterInfo` | `ChapterModel` (via `settings.arguments`) |

`ChapterInfo` reloads its data each build from `ModalRoute.of(context).settings.arguments`
and decodes `assets/json/chapter_info_<id>.json`.

## Data layer

- **Table** `chapter (id_chapter INTEGER PK, name_chapter TEXT, activated BOOLEAN)`.
- **Inversion**: `activated == 0` ⇒ unlocked (`true`), `activated == 1` ⇒ locked (`false`).
  Kept for compatibility with existing databases; do not "fix" silently (see `MISSING_ELEMENTS.md`).
- **DB file**: Android → `route.db`; other platforms → `testdb.db`.
- **Seeding**: `initializeDB()` inserts 6 chapters (class 1 activated) when the table is empty.
- **Unlock logic**: `updateChapter` sets `activated = 0`; `cleanProgress` re-locks chapters 2..6.

## Content assets

- Text: `assets/json/chapter_info_<id>.json` — a JSON array of `{ "info": "..." }` objects.
- Images: `assets/images/info_<id>_<n>.png` (per paragraph `n`).
- The `<id>` must match `id_chapter` (1..6). Adding a chapter means adding the JSON,
  images, seeding entry, and the map icon in `ContextualMap`.
- Sources: chapter texts are original syntheses based on EcuRed
  (<https://www.ecured.cu>) and Wikipedia ES (<https://es.wikipedia.org>, CC BY-SA 4.0),
  last revised January 2027. Reused wording from Wikipedia is CC BY-SA; keep the
  attribution here when editing content.

## Cross-cutting

- **styles/button_style.dart** — `buttonStyle`, `iconButtonStyle`, `iconButtonEnabledStyle`,
  `dialogButtonStyle`, all built from the `ColorScheme`.
- **widgets/** — `gradient()` background, `info_sheet` bottom sheet (with EN/ES toggle and
  GitHub/Email launch), `confirmDialogWidget`, `errorDialogWidget`.
- **utils/** — `enum_types.dart` (`InputTypes`, `LanguageEnum`, `LinkTypes`), `tuple.dart`.

## Engineering notes / constraints

- No test suite yet; `flutter_lints` is the only automated gate.
- Keep SQL inside `services/`; keep state mutations inside `providers/`.
- Platform branching lives in `main.dart` and `DBService._openDB()` only.
- UI is heavily `MediaQuery`-driven (percentage-based sizing); changes there are visual and
  must be user-verified (see `CONTRIBUTING.md`).