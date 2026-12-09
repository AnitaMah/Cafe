import 'package:flutter/foundation.dart';

import '../models/cart_line.dart';

/// Holds the current cart. Plain [ChangeNotifier] on purpose — F3 hasn't
/// settled on Riverpod vs Provider yet (issue #5); this has no
/// dependency on either, so it drops into whichever wrapper F3 picks.
class CartController extends ChangeNotifier {
  final List<CartLine> _lines = [];

  List<CartLine> get lines => List.unmodifiable(_lines);

  double get subtotal =>
      _lines.fold(0, (sum, line) => sum + line.lineTotal);

  int get itemCount => _lines.fold(0, (sum, line) => sum + line.qty);

  void add(CartLine line) {
    _lines.add(line);
    notifyListeners();
  }

  void removeAt(int index) {
    if (index < 0 || index >= _lines.length) return;
    _lines.removeAt(index);
    notifyListeners();
  }

  void updateQty(int index, int qty) {
    if (index < 0 || index >= _lines.length) return;
    if (qty <= 0) {
      removeAt(index);
      return;
    }
    _lines[index] = _lines[index].copyWith(qty: qty);
    notifyListeners();
  }

  void clear() {
    _lines.clear();
    notifyListeners();
  }
}
