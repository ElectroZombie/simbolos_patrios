# Missing Elements

Elements not yet present in Símbolos Nacionales, ordered by priority (highest first).
Reviewed alongside [`TODO.md`](TODO.md) when finishing work.

## High

1. **Test coverage is thin** — `test/quiz_service_test.dart` covers the quiz SQL layer, but
   there are no widget or provider tests (sequential unlock, `activated` inversion, the
   pass-gated navigation flow). Add widget tests for the map states and quiz flow.
2. **`activated` inversion is confusing** — `activated == 0` means unlocked, `1` locked.
   Works, but is a footgun. Needs either documented reasoning or a migration with a
   version bump on the DB.

## Medium

3. **Release signing** — release APK is signed with debug keys (`android/app/build.gradle`).
   A real `keystore` + `key.properties` is missing.
4. **Kotlin 2.2.20 deprecation** — Flutter warns it will drop support for this KGP version;
   migrate to Kotlin ≥ 2.3.20 or Built-in Kotlin
   (<https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin/for-app-developers>).
   Also `sourceCompatibility`/`targetCompatibility` 8 is obsolete (raise to 11/17 when migrating).
5. **i18n scope** — `LanguageProvider` only toggles the info-sheet text; the app body is
   Spanish-only. Either implement full localization or document the limited scope.
6. **DB migration strategy** — `_openDB` uses `version: 1` with `onCreate` only; no `onUpgrade`.
   Schema changes will break existing installs.
7. **Error handling on URL launch** — `_launchUrl` throws on failure with no user-facing
   fallback; `url_launcher` platform support (Linux) may vary.

## Low

7. **Accessibility — partially addressed** — font scale, TTS and high-contrast mode landed
   in v1.8.0 (`SettingsProvider`); still missing semantic labels audit and fixed
   `MediaQuery` sizes in the map.
8. **Content management** — chapter text/images are baked into assets; editing needs a rebuild.
9. **CI** — no pipeline running `flutter analyze` / `flutter test` / build on push.
10. **App metadata** — `applicationId` still `com.example.educative_software` (default template).

## Not applicable (by design)

- No programmatic API → no `API.md`.
- No external SaaS integration → no `SAAS.md`.