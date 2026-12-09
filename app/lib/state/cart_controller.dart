import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/cart_line.dart';

/// Holds the cart as a flat list of [CartLine]s.
///
/// Adding a line that matches an existing one (same item, size, extras)
/// bumps its quantity instead of appending a duplicate row.
class CartController extends StateNotifier<List<CartLine>> {
  CartController() : super(const []);

  void add(CartLine line) {
    final index = state.indexWhere((l) => l.sameConfigAs(line));
    if (index == -1) {
      state = [...state, line];
      return;
    }
    final existing = state[index];
    final updated = existing.copyWith(qty: existing.qty + line.qty);
    state = [
      ...state.sublist(0, index),
      updated,
      ...state.sublist(index + 1),
    ];
  }

  void removeAt(int index) {
    if (index < 0 || index >= state.length) return;
    state = [...state.sublist(0, index), ...state.sublist(index + 1)];
  }

  void updateQty(int index, int qty) {
    if (index < 0 || index >= state.length) return;
    if (qty <= 0) {
      removeAt(index);
      return;
    }
    final updated = state[index].copyWith(qty: qty);
    state = [
      ...state.sublist(0, index),
      updated,
      ...state.sublist(index + 1),
    ];
  }

  void clear() => state = const [];
}

final cartProvider = StateNotifierProvider<CartController, List<CartLine>>(
  (ref) => CartController(),
);

final cartSubtotalProvider = Provider<double>((ref) {
  final lines = ref.watch(cartProvider);
  return lines.fold<double>(0, (sum, line) => sum + line.lineTotal);
});

final cartItemCountProvider = Provider<int>((ref) {
  final lines = ref.watch(cartProvider);
  return lines.fold<int>(0, (sum, line) => sum + line.qty);
});
