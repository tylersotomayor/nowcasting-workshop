# Nowcasting with High-Frequency Data — workshop

Course site for the Columbia workshop, a modernized rebuild of the BSE
"Nowcasting and Forecasting with High-Frequency Real-Time Data" elective.
Sibling project of [tylersotomayor.com](https://tylersotomayor.com); deploys to
`nowcasting.tylersotomayor.com` through GitHub Pages.

## Architecture

**Shared sources, coordinated outputs.** Each session's body, exercises, and
glossary are authored once and reused across:

- the course **website** (HTML with KaTeX math and live OJS interactives),
- **lecture notes** as a LaTeX-compiled PDF (linked as "Other Formats" on the page),
- a staged web and printable **solutions companion**,
- **slides** (reveal.js) as a sibling `slides.qmd` in the same session folder, and
- the aggregated **course handbook**, glossary, and index.

Interactive explorables (`interactives/`) are Observable JS cells embedded in
Quarto pages — they run entirely in the reader's browser, no server.

## Layout

- `_quarto.yml` — site config, nav, theme
- `theme.scss` — typography (Archivo / IBM Plex Mono, matching the main site)
- `sessions/NN-slug/` — one folder per session: `notes.qmd` (html+pdf),
  `slides.qmd` (revealjs), `references.bib`
- `interactives/` — browser-native explorables (OJS)
- `practica/` — project assignments + worked reference builds
- `capstone/` — the nowcasting-dashboard capstone spec

## Commands

| Command | Action |
|---|---|
| `quarto preview` | Live dev server |
| `quarto render` | Full build to `_site/` (needs LaTeX for the PDFs) |
| `python3 scripts/audit_session.py sessions/NN-slug` | Fast structural audit of one session |

## Authoring standard

Session 1 is the reference implementation for the course's editorial,
pedagogical, visual, and cross-format decisions. Read
[`docs/session-authoring-guide.md`](docs/session-authoring-guide.md) before
creating or revising a session. Repository-specific agent instructions live in
[`AGENTS.md`](AGENTS.md).

## Deploying

Pushing `main` starts `.github/workflows/deploy.yml`. The workflow installs
Quarto and TinyTeX, renders the complete site into `_site/`, and publishes the
artifact through GitHub Pages at the custom domain above.

## Content sources

Mined from the BSE course archive at
`~/BSE_2/nowcasting_forecasting/Macro2025/` (datasets, papers, session order).
Do not copy the original course's slides verbatim — all prose here is original.
