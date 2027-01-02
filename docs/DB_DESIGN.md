# DB Design — Símbolos Nacionales

Local SQLite database. This doc owns the schema; [`ARCHITECTURE.md`](ARCHITECTURE.md)
owns how the data layer is wired. Update this doc in the same commit as any schema change.

## Connection

| Platform | File | Factory |
|---|---|---|
| Android | `route.db` (in `getDatabasesPath()`) | `sqflite` `openDatabase` |
| Linux/desktop | `testdb.db` | `sqflite_common_ffi` `databaseFactoryFfi` |

Schema version: **1** for both. `quiz_result` is added idempotently (below), so no
`onUpgrade` is required and existing installs upgrade in place.

## Tables

### `chapter`

Course chapters. One row per class; the course is linear (chapter N unlocks N+1).

| Column | Type | Notes |
|---|---|---|
| `id_chapter` | INTEGER PRIMARY KEY | 1..10 |
| `name_chapter` | TEXT | display name (e.g. "El Himno de Bayamo") |
| `activated` | BOOLEAN/INT | **inverted**: `0` = unlocked, `1` = locked |

> ⚠️ **Historical inversion**: `activated == 0` means *unlocked*. Kept for backward
> compatibility with databases created before v1.8.0. Do not "fix" without a migration.

Seeded idempotently by `ChapterService.insertChapters` (`INSERT OR IGNORE`), so adding
chapters 7..10 to an existing install never touches existing rows/progress.

### `quiz_result`

End-of-chapter quiz outcomes. Created with `CREATE TABLE IF NOT EXISTS` on every DB open
(`QuizService.createTable`) — an idempotent schema upgrade with no version bump.

| Column | Type | Notes |
|---|---|---|
| `id_chapter` | INTEGER PRIMARY KEY | FK to `chapter.id_chapter` (1..10) |
| `passed` | INTEGER | `1` passed (score ≥ 3), `0` failed |
| `score` | INTEGER | correct answers (0..5) |
| `attempts` | INTEGER | times the quiz was taken/passed |

Relationship: one `quiz_result` (0..1) per `chapter`. Passing a quiz sets `passed = 1`
and unlocks the next `chapter` row (`activated = 0`).

## Operations

- **Read**: `DBService.getChapters()`, `getQuizResults()` → `ChapterBloc` emits
  `ChapterLoaded(chapters, quizResults)`.
- **Unlock next**: `ChapterService.updateChapter` sets `activated = 0` on chapter N+1.
- **Reset progress**: `DBService.cleanProgress()` re-locks chapters 2..10 and deletes all
  `quiz_result` rows (`QuizService.cleanProgress`).

## Tests

`test/quiz_service_test.dart` covers `quiz_result` CRUD + idempotent create + cleanProgress
against an in-memory FFI database.