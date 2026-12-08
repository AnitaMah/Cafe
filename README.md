# Corner Café — café website & app template

A responsive café website and a matching Flutter app, built as a design-and-code portfolio project. **Corner Café** is a fictional café: all names, the address and the menu are placeholders, so the template can be adapted to any real café.

**Live site:** https://anitamah.github.io/Cafe/website/
**Case study:** https://anitamah.github.io/Cafe/case-study.html

## What's inside

| Folder | What it is | Stack |
|---|---|---|
| [`website/`](website) | Website: home, menu, gallery with lightbox, events, opening hours, embedded map | HTML, CSS (custom properties, Grid), vanilla JS |
| [`app/`](app) | Mobile/desktop app with the same design: Home, Menu, Events, Location, Info | Flutter / Dart |

## Highlights

- **Mobile-first layout** with a single breakpoint; CSS split into one file per section
- **One design system**: colours and fonts are defined once in `website/css/tokens.css` and mirrored in the app theme
- **No backend, no build step** for the website; hosted on GitHub Pages
- Custom 404 page, favicon and social-share preview

## Adapt it to a real café

1. Replace the name, address and hours in `website/index.html`, `website/menu.html` and `app/lib/screens/`
2. Edit the menu in `website/menu.html` and `app/lib/data/menu_data.dart`
3. Change colours and fonts in `website/css/tokens.css` and `app/lib/theme/app_theme.dart`
4. Swap the placeholder images and update the map link and the Instagram link

## Run locally

Website: open `website/index.html` in a browser, or run:

```bash
python3 -m http.server   # then visit http://localhost:8000/website/
```

App: see [`app/README.md`](app/README.md).
