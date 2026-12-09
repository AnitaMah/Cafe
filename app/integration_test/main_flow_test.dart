// Scaffold for the Clay Bento main flow: Home → Menu → item detail →
// Add to cart → Cart → Checkout → order confirmation.
//
// Written against the widget names expected from issues #3 (F1: Home +
// Menu) and #4 (F2: item detail, cart, checkout) — those PRs are not
// merged yet, so several finders below are best guesses. Each one that
// may need adjusting is marked with a TODO.
//
// Run against a connected device/emulator:
//   flutter test integration_test/main_flow_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:cafe_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Home → Menu → item detail → cart → checkout → confirmation',
    (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // --- Home -------------------------------------------------------
      // TODO: confirm the live-status strip and featured card exist on
      // first launch once F1 (#3) lands.
      expect(find.text('Today\'s feature'), findsWidgets);

      // Jump to Menu via bottom nav.
      // TODO: confirm the nav item's label/icon key once F1 (#3) lands.
      final menuNavItem = find.widgetWithText(InkWell, 'Menu').first;
      await tester.tap(menuNavItem);
      await tester.pumpAndSettle();

      // --- Menu ---------------------------------------------------------
      // TODO: confirm MenuScreen renders a bento grid (GridView) rather
      // than the current ListView-based category list once F1 (#3) lands.
      expect(find.byType(GridView), findsWidgets);

      // Tap the first menu tile to open the item-detail bottom sheet.
      // TODO: replace with a stable key/finder once F1 (#3) defines the
      // tile widget (e.g. find.byKey(const Key('menu-tile-0'))).
      final firstTile = find.byType(GestureDetector).first;
      await tester.tap(firstTile);
      await tester.pumpAndSettle();

      // --- Item detail sheet -------------------------------------------
      // TODO: confirm the sheet exposes an "Add" button and a size
      // selector once F2 (#4) lands.
      final addButton = find.widgetWithText(ElevatedButton, 'Add');
      expect(addButton, findsOneWidget);
      await tester.tap(addButton);
      await tester.pumpAndSettle();

      // --- Cart -----------------------------------------------------------
      // TODO: confirm the cart nav item/badge once F2 (#4) lands.
      final cartNavItem = find.widgetWithText(InkWell, 'Cart').first;
      await tester.tap(cartNavItem);
      await tester.pumpAndSettle();

      expect(find.text('Checkout'), findsOneWidget);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Checkout'));
      await tester.pumpAndSettle();

      // --- Order confirmation ---------------------------------------------
      // TODO: confirm the confirmation screen shows an order_code once
      // F2 (#4) and B2 (#2, create-order) land.
      expect(find.textContaining('Order placed'), findsOneWidget);
    },
    skip: true, // TODO: unskip once F1 (#3) and F2 (#4) are merged.
  );
}
