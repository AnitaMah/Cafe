/// A single line in the cart: one item, one size, a chosen set of
/// extras, and how many of it.
class CartLine {
  final String itemId;
  final String itemName;
  final String sizeCode;
  final List<String> extras;
  final int qty;
  final double unitPrice;

  const CartLine({
    required this.itemId,
    required this.itemName,
    required this.sizeCode,
    required this.extras,
    required this.qty,
    required this.unitPrice,
  });

  double get lineTotal => unitPrice * qty;

  /// Whether [other] is the same configuration (item + size + extras),
  /// so adding it should bump [qty] instead of creating a new line.
  bool sameConfigAs(CartLine other) {
    if (itemId != other.itemId || sizeCode != other.sizeCode) return false;
    if (extras.length != other.extras.length) return false;
    final a = [...extras]..sort();
    final b = [...other.extras]..sort();
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  CartLine copyWith({
    String? itemId,
    String? itemName,
    String? sizeCode,
    List<String>? extras,
    int? qty,
    double? unitPrice,
  }) {
    return CartLine(
      itemId: itemId ?? this.itemId,
      itemName: itemName ?? this.itemName,
      sizeCode: sizeCode ?? this.sizeCode,
      extras: extras ?? this.extras,
      qty: qty ?? this.qty,
      unitPrice: unitPrice ?? this.unitPrice,
    );
  }
}
