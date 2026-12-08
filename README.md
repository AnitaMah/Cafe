# Naomi's Coffee Club — website & app

A responsive website and a matching Flutter app for a café in Heilbronn, built as a design-and-code portfolio project.

**Live site:** https://anitamah.github.io/Cafe/naomis-coffee-club/
**Case study:** https://anitamah.github.io/Cafe/case-study.html

> Concept / student project — not officially affiliated with the café.

## What's inside

| Folder | What it is | Stack |
|---|---|---|
| [`naomis-coffee-club/`](naomis-coffee-club) | Website: home, menu, gallery with lightbox, events, embedded map | HTML, CSS (custom properties, Grid), vanilla JS |
| [`naomis_app/`](naomis_app) | Mobile/desktop app with the same design: Home, Menu, Events, Location, Info | Flutter / Dart |
| [`docs/`](docs) | Brand brief, project plans, case study | Markdown |

## Highlights

- **Mobile-first layout** with a single breakpoint and CSS split into per-section files
- **One design system** — colours and fonts are defined once in `css/tokens.css` and mirrored in the app theme, so the whole project can be reskinned by editing tokens
- **No backend, no build step** for the website; hosted on GitHub Pages
- Custom 404 page, favicon and social-share preview

## Run locally

Website — open `naomis-coffee-club/index.html` in a browser, or:

```
python3 -m http.server   # then visit http://localhost:8000/naomis-coffee-club/
```

App — see [`naomis_app/README.md`](naomis_app/README.md).
