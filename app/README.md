# Corner Café — Flutter app

Companion app for the café website in [`../website`](../website).
It uses the same colours and fonts as the site (`css/tokens.css` → `lib/theme/app_theme.dart`).

## Screens

Five tabs with a bottom navigation bar: **Home**, **Menu**, **Events**, **Location**, **Info**.
All menu content lives in one file, `lib/data/menu_data.dart`.

## Run it

Requires the [Flutter SDK](https://docs.flutter.dev/get-started/install) (`flutter doctor` should pass).

```
flutter pub get
flutter run          # or: flutter run -d chrome / windows / macos / linux
flutter test
```

## Structure

```
lib/
├── main.dart            # app entry, theme, 5-tab navigation
├── theme/app_theme.dart # colours + typography shared with the website
├── data/menu_data.dart  # menu categories and items
└── screens/             # one file per tab
```
