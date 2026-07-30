# Nowcasting with High-Frequency Data — workshop

Course site for the Columbia workshop, a modernized rebuild of the BSE
"Nowcasting and Forecasting with High-Frequency Information" elective.
Sibling project of [tylersotomayor.com](https://tylersotomayor.com); deploys to
`nowcasting.tylersotomayor.com` (Cloudflare Pages custom domain — DNS at Porkbun,
one CNAME when we go live).

## Architecture

**One source, three outputs.** Each session is a Quarto document that compiles to:

- the course **website** (HTML with KaTeX math and live OJS interactives),
- **lecture notes** as a LaTeX-compiled PDF (linked as "Other Formats" on the page),
- **slides** (reveal.js) as a sibling `slides.qmd` in the same session folder.

Interactive explorables (`interactives/`) are Observable JS cells embedded in
Quarto pages — they run entirely in the reader's browser, no server.

## Layout

- `_quarto.yml` — site config, nav, theme
- `theme.scss` — typography (Archivo / IBM Plex Mono, matching the main site)
- `sessions/NN-slug/` — one folder per session: `notes.qmd` (html+pdf),
  `slides.qmd` (revealjs), `references.bib`
- `interactives/` — browser-native explorables (OJS)
- `practica/` — project assignments + worked instructor builds
- `capstone/` — the nowcasting-dashboard capstone spec

## Commands

| Command | Action |
|---|---|
| `quarto preview` | Live dev server |
| `quarto render` | Full build to `_site/` (needs LaTeX for the PDFs) |

## Deploying

Cloudflare Pages can't run Quarto natively; render in CI and publish `_site/`:
GitHub Action with `quarto-dev/quarto-actions/setup` + `quarto render`, then
`cloudflare/pages-action` (or `wrangler pages deploy _site`). Not wired up yet.

## Content sources

Mined from the BSE course archive at
`~/BSE_2/nowcasting_forecasting/Macro2025/` (datasets, papers, session order).
Do not copy instructor-authored slides verbatim — all prose here is original.
