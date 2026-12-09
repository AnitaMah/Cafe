# Café — Clay Bento app

A café ordering app, built as a design-and-code portfolio project. The café itself is fictional: all names, the address and the menu are placeholders, so the template can be adapted to any real café.

**Live app:** https://anitamah.github.io/Cafe/

## What's inside

| Folder | What it is | Stack |
|---|---|---|
| [`app/`](app) | The app: Home, Menu, Events, Location, Info | Flutter / Dart |
| [`supabase/`](supabase) | Backend: menu/order schema, RLS, Edge Functions | Postgres, Deno |

See [`README-backend.md`](README-backend.md) for the backend schema and API, and [`docs/`](docs) for the design checklist and QA protocol.

## Adapt it to a real café

1. Replace the name, address and hours in `app/lib/screens/`
2. Edit the menu in `app/lib/data/menu_data.dart` (and `supabase/seed.sql` if using the real backend)
3. Change colours and fonts in `app/lib/theme/app_theme.dart`

## Run locally

```bash
cd app
flutter pub get
flutter run -d chrome   # or any connected device
```

The live app above deploys automatically from `main` via `.github/workflows/deploy-pages.yml` whenever `app/` changes.
