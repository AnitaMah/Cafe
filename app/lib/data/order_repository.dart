import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/cart_line.dart';

/// What `create-order` hands back: enough to render the confirmation
/// screen without a second round trip.
class OrderConfirmation {
  final String orderCode;
  final double subtotal;
  final DateTime readyBy;

  const OrderConfirmation({
    required this.orderCode,
    required this.subtotal,
    required this.readyBy,
  });

  factory OrderConfirmation.fromJson(Map<String, dynamic> json) {
    return OrderConfirmation(
      orderCode: json['order_code'] as String,
      subtotal: (json['subtotal'] as num).toDouble(),
      readyBy: DateTime.parse(json['ready_by'] as String),
    );
  }
}

abstract class OrderRepository {
  Future<OrderConfirmation> createOrder(List<CartLine> lines);
}

/// Sends the cart to the `create-order` Edge Function, which is the
/// only place order totals are actually computed — this repository
/// never trusts [CartLine.unitPrice] for the final charge, it only
/// forwards the selections and reports back whatever the function
/// decides the price is.
class SupabaseOrderRepository implements OrderRepository {
  final SupabaseClient _client;

  SupabaseOrderRepository(this._client);

  @override
  Future<OrderConfirmation> createOrder(List<CartLine> lines) async {
    final payload = lines
        .map((line) => {
              'item_id': line.itemId,
              'size_code': line.sizeCode,
              'extras': line.extras,
              'qty': line.qty,
            })
        .toList();

    final response = await _client.functions.invoke(
      'create-order',
      body: {'items': payload},
    );

    if (response.status != 200) {
      throw OrderCreationException(
        'create-order returned ${response.status}',
      );
    }

    return OrderConfirmation.fromJson(
      response.data as Map<String, dynamic>,
    );
  }
}

class OrderCreationException implements Exception {
  final String message;
  OrderCreationException(this.message);

  @override
  String toString() => 'OrderCreationException: $message';
}
