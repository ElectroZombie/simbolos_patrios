# Visual Styles

Visual system for Símbolos Nacionales. Owned by this doc; [`ARCHITECTURE.md`](ARCHITECTURE.md)
covers how styles are wired in code.

## Theme

- **Material 3** (`useMaterial3: true`).
- **Font**: `Arial` (default family), with `Times new roman` used for the class number badges (`#1`..`#6`).
- Colors come from a fixed light `ColorScheme` defined in `main.dart`:

| Token | Value (ARGB) | Role |
|---|---|---|
| `surface` | `246,246,248,218` | Sheet background (cream) |
| `surfaceContainerHighest` | `242,242,235` | Screen background |
| `primary` | `130,175,218` | Gradient top / info button accent |
| `primaryFixed` | `10,100,142` | — |
| `secondary` | `20,46,50` | Button fill (dark teal) |
| `tertiary` | `27,59,73` | Borders, gradient bottom, headings |
| `onPrimaryFixedVariant` | `120,170,200` | AppBar background |
| `onPrimary` | `7,8,8` | Icons/text on primary |
| `onSecondary` | `195,203,203` | Text on secondary buttons |
| `onSurface` | `7,8,8` | Primary text |

## Background

`gradient(colors)` — vertical linear gradient from `primary` (top) to `tertiary` (bottom),
full-screen, behind every screen and the info sheet.

## Chapter screen (v1.8.0)

- **Hero card** (dark): eyebrow `CLASE N` + chapter name in **serif display** (22px, bold) + hint line.
- **Reading toolbar** (dark card): `A−  %  A+` (font scale, `SettingsProvider`), TTS play/stop
  (es-ES), high-contrast toggle.
- **Sections**: numbered badge + "Sección N de M" label, then illustration (optional,
  zoomable via `InteractiveViewer`) and justified text at `14 × fontScale`, line height 1.45.
  Chapters 7–10 have no images — text-only sections by design.
- **Section divider**: line — star — line (`sectionDivider`), the lone-star motif of the flag;
  numbered sections are legitimate (course reading order).
- **Evaluation card**: quiz CTA with completion state (`✓ CLASE COMPLETADA` + score, or
  "Comenzar" with the 3-of-5 pass rule); nav row prev/next gated by quiz completion; horizontal
  swipe navigates too.
- **Himno player** (chapter 2 only): dark card, play/stop, "Coro Nacional CTC".

## Map states (v1.8.0)

| State | Icon | Fill |
|---|---|---|
| Completed | `check_circle_rounded` | green (#4CAF50) |
| Available | `star_rounded` | `colors.primary` (light blue) |
| Locked | `lock_outline_rounded` | gray |

Plus a progress card (`LinearProgressIndicator` + "N / 10").

## High-contrast theme

`SettingsProvider.highContrast` swaps the `ColorScheme` for a white/near-black scheme with
official azul turquí (#0035AD) — for bright classrooms.

## Buttons (`styles/button_style.dart`)

- `buttonStyle` — 120×45, rounded 30, `secondary` fill, `tertiary` border 1.75, bold 12px.
- `iconButtonStyle` — 55×55, circular (radius 28), same palette.
- `iconButtonEnabledStyle(colors, enabled)` — 60×60, circular; `enabled` 0 = green (done),
  1 = red (locked), 2 = primary (in-progress).
- `dialogButtonStyle` — 100×30, bold 8px, for dialog actions.
- `quizOptionStyle(colors, state)` — 0 neutral / 1 correct (green border) / 2 wrong picked
  (red border) / 3 dimmed; rounded 10, left-aligned full-width options.

## Layout conventions

- Sizing is **percentage-of-viewport** via `MediaQuery` (e.g. `height * 3/10`,
  `width * 9.5/10`). Keep this approach for responsive consistency.
- Cards: transparent fill, `tertiary` border 1.75, corner radius 5, centered.
- Body text: 14px, justified, `surfaceContainerHighest` on dark cards / dark text on light cards.
- AppBar: `onPrimaryFixedVariant` background, centered title (18–20px).

## Assets

- Logo: `assets/images/logo.png`.
- Map background: `assets/images/landing.png`.
- Chapter images: `assets/images/info_<id>_<n>.png`.

## Changing styles

Any change here is **visual** — verify with the user after building (see
[`CONTRIBUTING.md`](CONTRIBUTING.md)). Do not edit the `ColorScheme` values without a
reason; other screens reference them by token.