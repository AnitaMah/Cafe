import '../models/cart_line.dart';

/// What the checkout screen gets back once an order is placed.
class OrderConfirmation {
  final String orderCode;
  final double subtotal;
  final DateTime readyBy;

  const OrderConfirmation({
    required this.orderCode,
    required this.subtotal,
    required this.readyBy,
  });
}

/// Creates orders. The real implementation (issue #2 / B2) calls the
/// Supabase `create-order` Edge Function and must be the only place
/// that treats its result as the final price.
abstract class OrderRepository {
  Future<OrderConfirmation> createOrder(List<CartLine> lines);
}

/// Stands in for the real backend until B2's `create-order` function
/// is live. No network calls — just enough to exercise the checkout
/// flow end to end.
class MockOrderRepository implements OrderRepository {
  @override
  Future<OrderConfirmation> createOrder(List<CartLine> lines) async {
    await Future.delayed(const Duration(milliseconds: 600));

    final subtotal = lines.fold<double>(0, (sum, l) => sum + l.lineTotal);
    final code =
        'A${(DateTime.now().millisecondsSinceEpoch ~/ 1000) % 10}-'
        '${(100 + DateTime.now().millisecond).toString().padLeft(3, '0')}';

    return OrderConfirmation(
      orderCode: code,
      subtotal: subtotal,
      readyBy: DateTime.now().add(const Duration(minutes: 12)),
    );
  }
}
