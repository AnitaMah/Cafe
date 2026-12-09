# Café app (Flutter)

A café ordering app in the "Clay Bento" style. It runs on web, Android, iOS and desktop.
**Live (Flutter Web):** https://anitamah.github.io/Cafe/

## Screens

**Home** (live "right now" strip: queue, what's on the bar, free tables), **Menu**, **Events**, **Location** and **Info**, plus an item detail sheet, a **cart** and an **order confirmation** screen.

## How it works

- **State:** Riverpod. `CartController` holds the cart.
- **Data:** screens depend on repository interfaces, not on a concrete backend.
  - `MockMenuRepository` / mock orders: work offline with no setup.
  - `SupabaseMenuRepository`: the real backend. It can be wrapped in `CachedMenuRepository`, which keeps the last menu in `shared_preferences`.
  - Orders go to the `create-order` Edge Function. The server computes the total, and the app never trusts its own prices for the final charge.
- **Theme:** colours and typography in `lib/theme/app_theme.dart`.

## Run it

Requires the [Flutter SDK](https://docs.flutter.dev/get-started/install).

```bash
flutter pub get
flutter run -d chrome        # or any connected device
flutter test                 # unit tests
flutter test integration_test
```

To use the real backend, copy `../.env.example` and see [`../README-backend.md`](../README-backend.md).

## Structure

```
lib/
├── main.dart          # app entry, theme, 5-tab navigation
├── config/            # Supabase configuration
├── data/              # menu data, menu & order repositories (mock, Supabase, cached)
├── models/            # cart line, menu item reference
├── state/             # cart controller (Riverpod)
├── screens/           # home, menu, item sheet, cart, order confirmation, events, location, info
└── theme/             # Clay Bento colours and typography
test/                  # cart controller and cached repository tests
integration_test/      # main ordering flow
```
