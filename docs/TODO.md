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
- [x] Toolchain de Android actualizado (Gradle 9.7.1, AGP 9.1.0, Kotlin 2.2.20) — APK v1.7.7
      reconstruido e instalado en Android 14 (SM A245M, dic 2026).
- [x] Contenido de los 6 capítulos enriquecido y corregido con fuentes EcuRed/Wikipedia
      (ene 2027): corrección de orquestador del Himno (Muñoz Cedeño), fecha del decreto
      del Escudo (24/4/1906), familia botánica de la flor mariposa, datos sin fuente de la
      palma real eliminados, y tercer bloque de la bandera (datos de la enseña) completado.

## Backlog — propuestas UI/UX y de contenido (ene 2027, pendientes de aprobación)

**Mejoras de UI/UX y funcionalidad:**

1. **Progreso visible en el mapa de contenidos** — contador "3/6 clases completadas" y
   estados visuales claros por clase: ✓ verde (completada), azul (disponible), gris con
   candado (bloqueada). Hoy los colores verde/rojo/azul del `iconButtonEnabledStyle` no
   comunican el estado de un vistazo.
2. **Cuestionarios por capítulo** — 3-5 preguntas al final de cada clase; aprobar
   desbloquea la siguiente (sustituye el "dos toques" del `touchCount`). Puntaje en
   SQLite (tabla nueva). Convierte el curso en evaluación real.
3. **Modo lectura accesible** — control de tamaño de fuente (A−/A+), lectura en voz alta
   opcional (`flutter_tts`), swipe lateral entre secciones y alto contraste. Ataca el punto
   de accesibilidad de `MISSING_ELEMENTS.md`.
4. **Galería multimedia ampliada** — más imágenes por capítulo con zoom
   (`InteractiveViewer`), audio del Himno con letra (los wav/mp3 ya existen en
   `informacion/`), y los vídeos del Himno como secciones audiovisuales.
5. **Biblioteca de consulta** — modo de acceso libre a las clases ya completadas con
   búsqueda de términos, para usar la app como material de referencia en el aula.

**Nuevos elementos de contenido:**

6. **Ficha técnica por símbolo** — widget estructurado (nombre científico, autor, año,
   fecha de adopción) en vez de texto corrido.
7. **"¿Sabías que…?"** — curiosidades por capítulo (p. ej. la estrella apuntaba a la
   derecha al principio; el tocororo muere en cautiverio).
8. **Cronología interactiva** — línea de tiempo 1849→1867→1868→1869→1902→1906→1936→2019.
9. **Glosario** — vexilología, heráldica, adarga, gorro frigio, mambí, Te Deum…
10. **Anexo Ley n.º 128/2019** — el texto íntegro (el PDF ya está en `informacion/`)
    como sección consultable.

## Pending (by priority)

1. **Tests** — no existe `test/`. Añadir al menos un test de `ChapterService`/`ChapterModel`
   (lógica no trivial: inversión `activated`, desbloqueo).
2. **Limpieza de deuda de datos** — documentar y, si se decide, corregir la inversión
   `activated == 0 ⇒ unlocked` sin romper bases existentes (ver `MISSING_ELEMENTS.md`).
3. **Migrar Kotlin 2.2.20 → ≥ 2.3.20 o Built-in Kotlin** — Flutter deprecará 2.2.20
   (advertencia en cada build; ver `MISSING_ELEMENTS.md`).
4. **Idioma real** — el toggle EN/ES solo afecta al panel de información; el resto de la app
   está en español. Internacionalizar de verdad o documentar el alcance actual.
5. **Firma de release** — el APK de release se firma con la clave de debug
   (`android/app/build.gradle`); configurar un `keystore` propio.
6. **Gestión de contenido** — mover textos/imágenes fuera del bundle a algo editable sin
   recompilar (si el caso de uso lo requiere).
7. **Accesibilidad** — revisar contraste, tamaños táctiles y etiquetas semánticas.

## Evergreen

- Mantener `docs/` actualizado tras cada paso lógico.
- Verificar visualmente cada cambio de UI con el usuario antes de darlo por terminado.
- Commit por paso lógico; etiquetar (`vX.Y.Z`) solo hitos reales.

## Versioning

This project uses milestone-style `v0.x.y` until the first public stable, then
`vMajor.Minor.Patch`. Current app version: `1.7.7` (see `pubspec.yaml`).