import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cafe_app/models/cart_line.dart';
import 'package:cafe_app/state/cart_controller.dart';

CartLine espressoOrangeM({List<String> extras = const [], int qty = 1}) {
  // Base price 5.50 + size M delta 0.50 + extras (oat 0.50, shot 0.80).
  var price = 5.50 + 0.50;
  if (extras.contains('oat')) price += 0.50;
  if (extras.contains('shot')) price += 0.80;
  return CartLine(
    itemId: 'c3',
    itemName: 'Espresso Orange',
    sizeCode: 'M',
    extras: extras,
    qty: qty,
    unitPrice: price,
  );
}

void main() {
  group('CartController', () {
    test('adding a new configuration appends a line', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(cartProvider.notifier).add(espressoOrangeM(extras: ['oat']));

      final lines = container.read(cartProvider);
      expect(lines, hasLength(1));
      expect(lines.first.qty, 1);
      expect(lines.first.unitPrice, closeTo(6.50, 0.001));
    });

    test('adding the same configuration again bumps qty, not a new line', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(cartProvider.notifier);
      notifier.add(espressoOrangeM(extras: ['oat']));
      notifier.add(espressoOrangeM(extras: ['oat']));

      final lines = container.read(cartProvider);
      expect(lines, hasLength(1));
      expect(lines.first.qty, 2);
    });

    test('a different size or extras is a separate line', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(cartProvider.notifier);
      notifier.add(espressoOrangeM(extras: ['oat']));
      notifier.add(espressoOrangeM(extras: ['shot']));

      expect(container.read(cartProvider), hasLength(2));
    });

    test('subtotal matches size + extras + qty across multiple lines', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(cartProvider.notifier);
      // 2x Espresso Orange, M, +oat +shot: (5.50 + 0.50 + 0.50 + 0.80) * 2 = 14.60
      notifier.add(espressoOrangeM(extras: ['oat', 'shot'], qty: 2));
      // 1x Granola Bowl, S, no extras: 9.50
      notifier.add(const CartLine(
        itemId: 'b3',
        itemName: 'Granola Bowl',
        sizeCode: 'S',
        extras: [],
        qty: 1,
        unitPrice: 9.50,
      ));

      expect(container.read(cartSubtotalProvider), closeTo(24.10, 0.001));
      expect(container.read(cartItemCountProvider), 3);
    });

    test('removeAt drops exactly that line', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(cartProvider.notifier);
      notifier.add(espressoOrangeM(extras: ['oat']));
      notifier.add(espressoOrangeM(extras: ['shot']));
      notifier.removeAt(0);

      final lines = container.read(cartProvider);
      expect(lines, hasLength(1));
      expect(lines.first.extras, ['shot']);
    });

    test('updateQty to zero removes the line', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(cartProvider.notifier);
      notifier.add(espressoOrangeM());
      notifier.updateQty(0, 0);

      expect(container.read(cartProvider), isEmpty);
    });
  });
}
