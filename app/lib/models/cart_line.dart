/// A single line in the cart: one item, one chosen size, its extras,
/// and how many.
class CartLine {
  final String itemId;
  final String itemName;
  final String sizeCode; // 'S' | 'M' | 'L'
  final List<String> extras; // e.g. ['oat', 'shot']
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

  CartLine copyWith({int? qty}) => CartLine(
        itemId: itemId,
        itemName: itemName,
        sizeCode: sizeCode,
        extras: extras,
        qty: qty ?? this.qty,
        unitPrice: unitPrice,
      );
}
