import 'package:flutter/material.dart';

import '../data/order_repository.dart';

class _ClayColors {
  _ClayColors._();
  static const cocoaBg = Color(0xFF2B2017);
  static const surface = Color(0xFF352819);
  static const mint = Color(0xFF8FD9B6);
  static const clayInk = Color(0xFF241A10);
  static const fg = Color(0xFFF8EFE0);
  static const fgMuted = Color(0xFFBBA98D);
  static const line = Color(0xFF4A3A26);
}

/// The "order placed" screen (frame 5 of the design spread) — didn't
/// exist in the codebase before this issue.
class OrderConfirmationScreen extends StatelessWidget {
  final OrderConfirmation confirmation;
  final VoidCallback onBackToMenu;

  const OrderConfirmationScreen({
    super.key,
    required this.confirmation,
    required this.onBackToMenu,
  });

  @override
  Widget build(BuildContext context) {
    final ready = TimeOfDay.fromDateTime(confirmation.readyBy).format(context);

    return Scaffold(
      backgroundColor: _ClayColors.cocoaBg,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: const BoxDecoration(
                    color: _ClayColors.mint,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(46),
                      bottomLeft: Radius.circular(42),
                      bottomRight: Radius.circular(34),
                    ),
                  ),
                  child: const Icon(Icons.check, color: _ClayColors.clayInk, size: 32),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Order placed!',
                  style: TextStyle(
                    color: _ClayColors.fg,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  "We'll have it ready at the counter soon.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _ClayColors.fgMuted, fontSize: 13),
                ),
                const SizedBox(height: 22),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(
                    color: _ClayColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _ClayColors.line),
                  ),
                  child: Column(
                    children: [
                      _TicketRow(label: 'Order', value: confirmation.orderCode),
                      _TicketRow(
                        label: 'Total',
                        value: '€${confirmation.subtotal.toStringAsFixed(2)}',
                      ),
                      _TicketRow(label: 'Ready by', value: ready, isLast: true),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: onBackToMenu,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _ClayColors.fg,
                      side: const BorderSide(color: _ClayColors.line, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Back to menu',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TicketRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;

  const _TicketRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: _ClayColors.line, width: 0.6)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: _ClayColors.fgMuted, fontSize: 13)),
          Text(
            value,
            style: const TextStyle(
              color: _ClayColors.fg,
              fontWeight: FontWeight.w700,
              fontSize: 13,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
