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

## Buttons (`styles/button_style.dart`)

- `buttonStyle` — 120×45, rounded 30, `secondary` fill, `tertiary` border 1.75, bold 12px.
- `iconButtonStyle` — 55×55, circular (radius 28), same palette.
- `iconButtonEnabledStyle(colors, enabled)` — 60×60, circular; `enabled` 0 = green (done),
  1 = red (locked), 2 = primary (in-progress).
- `dialogButtonStyle` — 100×30, bold 8px, for dialog actions.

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