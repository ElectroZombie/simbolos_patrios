# Contributing — Símbolos Nacionales

Guide and canon for contributors. Read this before opening a PR.

## Licensing & legal

- Author: Eric Michel Villavicencio Reyes (ElectroZombie).
- Third-party dependencies retain their own licenses (Flutter BSD-3, sqflite MIT,
  flutter_bloc MIT, url_launcher BSD-3, shared_preferences BSD-3, audioplayers BSD-3).
  Do not vendor third-party code without preserving its license and attribution.
- Multimedia assets under `informacion/` are source material (git-ignored) and are not
  distributed. Do not commit them.
- If you add a dependency, record its license in the PR description and update this
  section if the distribution terms change.

## Conventions (canon)

- **Language**: Dart, 2-space indentation, `flutter_lints` clean (`flutter analyze` must pass).
- **Style**: prefer `const`; keep the surrounding style; no new dependencies for a few lines.
- **Layers**: respect the boundaries in [`ARCHITECTURE.md`](ARCHITECTURE.md).
  - SQL only in `services/`.
  - State mutations only in `blocs/` (BLoC events); views dispatch, never mutate.
  - Views/widgets do not access the DB or business rules.
- **Naming**: classes `UpperCamelCase`, files/methods `snake_case`/`lowerCamelCase` as in the codebase.
- **Content**: chapter text in `assets/json/chapter_info_<id>.json`, quiz in
  `assets/json/quiz_<id>.json`; images `assets/images/info_<id>_<n>.png`. `<id>` must
  match `id_chapter` (1..10).

## Workflow

1. `flutter pub get`
2. Branch from `main`.
3. Make the smallest complete change that solves the task; keep callers/tests/fixtures working.
4. `flutter analyze` (and `flutter test` once tests exist).
5. **Visual verification**: for any UI/style/layout change, ask the author to confirm what
   they see. A green build is not proof the UI is correct.
6. Commit with the user's **global** git identity (do not set project-local overrides unless asked).
7. Update the owning doc in `docs/` for anything you changed.
8. Open a PR describing what changed, why, and what was verified vs. skipped.

## Commit messages

- One logical change per commit; present-tense, imperative subject (e.g. `Add chapter 7 seed`).
- Reference related items from [`TODO.md`](TODO.md) when applicable.

## Tags

- Semantic-ish `vX.Y.Z` only for real milestones (`git tag -a vX.Y.Z -m "..."`).
- Never tag intermediate/WIP/build commits. When unsure, don't tag.

## Don't

- Don't commit `build/`, `.dart_tool/`, `informacion/`, or secrets.
- Don't change the `activated` inversion without a migration plan (see [`MISSING_ELEMENTS.md`](MISSING_ELEMENTS.md)).
- Don't add large assets without discussing size/impact first.