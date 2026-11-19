# TODO — Roadmap

Roadmap for Símbolos Nacionales. Done items are kept for history; pending items are
prioritized. Ordered by priority.

## Done

- [x] Curso lineal de 6 clases (bandera, himno, escudo, flor mariposa, tocororo, palma real).
- [x] Navegación con rutas: Landing → Contenidos → Clase.
- [x] Persistencia de progreso en SQLite (`route.db` / `testdb.db`).
- [x] Desbloqueo secuencial de clases y reinicio de progreso.
- [x] Panel de información (ⓘ) con toggle de idioma EN/ES.
- [x] Diálogos de confirmación y error reutilizables.
- [x] Tema Material 3 y estilos de botón centralizados (`styles/button_style.dart`).
- [x] Soporte Android + Linux de escritorio (sqflite / sqflite FFI).
- [x] Build de APK documentado en `BUILD_ANDROID.md`.
- [x] Documentación canónica en `docs/` y guía para agentes en `AGENTS.md`.

## Pending (by priority)

1. **Tests** — no existe `test/`. Añadir al menos un test de `ChapterService`/`ChapterModel`
   (lógica no trivial: inversión `activated`, desbloqueo).
2. **Limpieza de deuda de datos** — documentar y, si se decide, corregir la inversión
   `activated == 0 ⇒ unlocked` sin romper bases existentes (ver `MISSING_ELEMENTS.md`).
3. **Idioma real** — el toggle EN/ES solo afecta al panel de información; el resto de la app
   está en español. Internacionalizar de verdad o documentar el alcance actual.
4. **Firma de release** — el APK de release se firma con la clave de debug
   (`android/app/build.gradle`); configurar un `keystore` propio.
5. **Gestión de contenido** — mover textos/imágenes fuera del bundle a algo editable sin
   recompilar (si el caso de uso lo requiere).
6. **Accesibilidad** — revisar contraste, tamaños táctiles y etiquetas semánticas.

## Evergreen

- Mantener `docs/` actualizado tras cada paso lógico.
- Verificar visualmente cada cambio de UI con el usuario antes de darlo por terminado.
- Commit por paso lógico; etiquetar (`vX.Y.Z`) solo hitos reales.

## Versioning

This project uses milestone-style `v0.x.y` until the first public stable, then
`vMajor.Minor.Patch`. Current app version: `1.7.7` (see `pubspec.yaml`).